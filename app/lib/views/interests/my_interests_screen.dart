import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/interest_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/date_time_format.dart';
import 'participant_card.dart';

class MyInterestsScreen extends StatefulWidget {
  const MyInterestsScreen({super.key});

  @override
  State<MyInterestsScreen> createState() => _MyInterestsScreenState();
}

class _MyInterestsScreenState extends State<MyInterestsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InterestController>().load();
    });
  }

  Future<void> _confirmCancel(InterestSession session) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.myInterestsCancelConfirmTitle),
        content: Text(l10n.myInterestsCancelConfirmMessage(session.interest.placeName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.myInterestsCancelAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final controller = context.read<InterestController>();
    final failure = await controller.cancel(session.interest);
    if (failure != null && mounted) {
      final message = failure == CancelInterestFailure.tooLate
          ? l10n.interestCancellationTooLate
          : l10n.commonGenericError;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<InterestController>();
    final localeName = Localizations.localeOf(context).toString();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.load,
          child: _buildBody(context, controller, localeName),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, InterestController controller, String localeName) {
    final l10n = AppLocalizations.of(context);

    if (controller.isLoading && controller.sessions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.hasError && controller.sessions.isEmpty) {
      return _emptyState(l10n.commonGenericError);
    }

    if (controller.sessions.isEmpty) {
      return _emptyState(l10n.myInterestsEmpty);
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      itemCount: controller.sessions.length,
      itemBuilder: (context, index) {
        final session = controller.sessions[index];
        return _SessionSection(
          session: session,
          localeName: localeName,
          onCancel: () => _confirmCancel(session),
        );
      },
    );
  }

  Widget _emptyState(String message) {
    // ListView (não apenas Center) para o RefreshIndicator funcionar mesmo sem conteúdo.
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 96, horizontal: 24),
          child: Center(child: Text(message, textAlign: TextAlign.center)),
        ),
      ],
    );
  }
}

class _SessionSection extends StatelessWidget {
  const _SessionSection({required this.session, required this.localeName, required this.onCancel});

  final InterestSession session;
  final String localeName;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final interest = session.interest;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(interest.placeName, style: theme.textTheme.titleMedium),
                      Text(
                        DateTimeFormat.dateAndTime(interest.date, interest.time, localeName),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.myInterestsCancelAction,
                  icon: const Icon(Icons.close),
                  onPressed: onCancel,
                ),
              ],
            ),
          ),
          ...session.participants.map((p) => ParticipantCard(participant: p)),
          const Divider(height: 24),
        ],
      ),
    );
  }
}
