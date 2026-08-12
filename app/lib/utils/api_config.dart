import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  /// URL base do backend.
  /// - Web/desktop: localhost direto.
  /// - Emulador Android: 10.0.2.2 aponta para o localhost da máquina host.
  /// - Dispositivo físico: sobrescrever com o IP da máquina na rede local.
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:3000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  /// Origem do backend sem o sufixo `/api`, usada para resolver caminhos
  /// relativos retornados pela API (ex: proxy de fotos de locais).
  static String get origin => baseUrl.replaceFirst(RegExp(r'/api$'), '');
}
