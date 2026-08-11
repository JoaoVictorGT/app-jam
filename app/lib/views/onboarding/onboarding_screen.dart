import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/onboarding_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/instrument_model.dart';
import '../../utils/instrument_labels.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  int _totalSteps(OnboardingController controller) => 3 + controller.selectedInstruments.length;

  bool _canGoNext(OnboardingController controller, List<InstrumentType> instrumentSteps) {
    if (_step == 0) return true;
    if (_step == 1) return controller.selectedInstruments.isNotEmpty;
    final lastStep = _totalSteps(controller) - 1;
    if (_step == lastStep) return controller.canSubmit;
    final instrument = instrumentSteps[_step - 2];
    return controller.levels.containsKey(instrument);
  }

  Future<void> _onNext(OnboardingController controller) async {
    final lastStep = _totalSteps(controller) - 1;
    if (_step < lastStep) {
      setState(() => _step++);
      return;
    }

    final user = await controller.submit();
    if (user != null && mounted) {
      context.read<AuthController>().applyUpdatedUser(user);
    } else if (mounted) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.commonGenericError)),
      );
    }
  }

  void _onBack() {
    if (_step > 0) setState(() => _step--);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<OnboardingController>();
    final instrumentSteps = controller.selectedInstruments.toList(growable: false);
    final totalSteps = _totalSteps(controller);
    final step = _step.clamp(0, totalSteps - 1);
    final lastStep = totalSteps - 1;
    final isLastStep = step == lastStep;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (step > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: LinearProgressIndicator(value: (step + 1) / totalSteps),
              ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: KeyedSubtree(
                        key: ValueKey(step),
                        child: _buildStepContent(context, l10n, controller, step, lastStep, instrumentSteps),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  if (step > 0)
                    TextButton(onPressed: _onBack, child: Text(l10n.commonBack)),
                  const Spacer(),
                  SizedBox(
                    width: 160,
                    child: PrimaryButton(
                      label: step == 0
                          ? l10n.onboardingStart
                          : (isLastStep ? l10n.commonFinish : l10n.commonNext),
                      isLoading: controller.isSubmitting,
                      onPressed: _canGoNext(controller, instrumentSteps)
                          ? () => _onNext(controller)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(
    BuildContext context,
    AppLocalizations l10n,
    OnboardingController controller,
    int step,
    int lastStep,
    List<InstrumentType> instrumentSteps,
  ) {
    if (step == 0) return _WelcomeCard(l10n: l10n);
    if (step == 1) return _InstrumentSelectionCard(l10n: l10n, controller: controller);
    if (step == lastStep) return _BandCard(l10n: l10n, controller: controller);

    final instrument = instrumentSteps[step - 2];
    return _LevelSelectionCard(l10n: l10n, controller: controller, instrument: instrument);
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.onboardingWelcomeTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.onboardingWelcomeSubtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}

class _InstrumentSelectionCard extends StatelessWidget {
  const _InstrumentSelectionCard({required this.l10n, required this.controller});

  final AppLocalizations l10n;
  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.onboardingInstrumentsTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: InstrumentType.values.map((instrument) {
            final selected = controller.selectedInstruments.contains(instrument);
            return ChoiceChip(
              label: Text(instrument.label(l10n)),
              selected: selected,
              onSelected: (_) => controller.toggleInstrument(instrument),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _LevelSelectionCard extends StatelessWidget {
  const _LevelSelectionCard({
    required this.l10n,
    required this.controller,
    required this.instrument,
  });

  final AppLocalizations l10n;
  final OnboardingController controller;
  final InstrumentType instrument;

  @override
  Widget build(BuildContext context) {
    final selectedLevel = controller.levels[instrument];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.onboardingLevelTitle(instrument.label(l10n)),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: InstrumentLevel.values.map((level) {
            return ChoiceChip(
              label: Text(level.label(l10n)),
              selected: selectedLevel == level,
              onSelected: (_) => controller.setLevel(instrument, level),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BandCard extends StatelessWidget {
  const _BandCard({required this.l10n, required this.controller});

  final AppLocalizations l10n;
  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.onboardingBandQuestion,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ChoiceChip(
              label: Text(l10n.commonYes),
              selected: controller.playsInBand,
              onSelected: (_) => controller.setPlaysInBand(true),
            ),
            const SizedBox(width: 12),
            ChoiceChip(
              label: Text(l10n.commonNo),
              selected: !controller.playsInBand,
              onSelected: (_) => controller.setPlaysInBand(false),
            ),
          ],
        ),
        if (controller.playsInBand) ...[
          const SizedBox(height: 24),
          AppTextField(
            label: l10n.onboardingBandNameLabel,
            onChanged: controller.setBandName,
          ),
        ],
      ],
    );
  }
}
