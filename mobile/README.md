# Atlas Nav — Módulo Mobile (Flutter + Android)

Produto mobile oficial organizado por **funcionalidades (*feature-first*)** com foco estrito no núcleo de navegação:
- `home`
- `location`
- `maps`
- `destinations`
- `navigation`
- `settings`

O protótipo web legado em `/src/` permanece isolado na raiz do repositório e não faz parte deste aplicativo mobile.

## Pré-requisitos (ambiente local / CI)
- Flutter `>= 3.44.0` (testado no CI com canal `stable`)
- Dart `>= 3.8.0`
- Android SDK (`minSdk 24`, `compileSdk 35`, `targetSdk 35`)
- Java 17

## Configuração segura de chaves (sem segredos no código)
Na Etapa 1 nenhuma API paga está ativa. A partir da Etapa 2, configure a chave Android restrita (package + SHA-1) em `android/local.properties` (ignorado pelo Git) ou via variável de ambiente `MAPS_API_KEY`:

```properties
MAPS_API_KEY=SUA_CHAVE_ANDROID_RESTRITA
```

## Análise estática e testes (Etapa 1)
```bash
cd mobile
flutter pub get
flutter analyze --fatal-infos --fatal-warnings
flutter test --reporter expanded
```

No repositório, o workflow `.github/workflows/mobile_ci.yml` automatiza essas verificações com Flutter SDK oficial.
