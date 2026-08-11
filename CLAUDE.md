# AppJam — Documento Mestre para Claude Code

App multiplataforma (Android, iOS, Web, Windows) em Flutter para conectar músicos e ajudá-los a marcar
sessões em estúdios/locais reais (via Google Places), com sistema de "interesse" que revela participantes
sem expor o local para o dono do estúdio.

---

## 1. Stack e decisões de arquitetura

| Camada | Escolha | Por quê |
|---|---|---|
| Frontend | Flutter 3.x (Android/iOS/Web/Windows) | Já definido |
| Gerenciamento de estado | Provider | Mapeia bem em MVC: Controller = `ChangeNotifier` |
| Backend | Node.js + Express + TypeScript | Necessário pois NeonDB é só Postgres puro; Node é o que o Claude Code gera com mais consistência |
| ORM | Prisma | Suporte nativo ótimo ao Neon (connection pooling serverless) |
| Banco | NeonDB (Postgres) | Já definido |
| Autenticação | JWT (access + refresh) + bcrypt, implementada no backend próprio | Evita duplicar identidade com provedor externo; fica tudo sob seu controle |
| Storage de fotos | Cloudflare R2 (S3-compatible) | Neon não guarda arquivos; R2 tem free tier generoso |
| Geolocalização | pacote `geolocator` | Padrão Flutter |
| Locais/estúdios | Google Places API (Nearby/Text Search), chamada **via backend** (proxy) | Nunca expor a chave da Places API direto no Flutter Web/Windows |
| i18n | `flutter_localizations` + `intl` (.arb) | 4 idiomas: PT-BR, EN-UK, ES-ES, DE-DE |
| Deploy backend | Railway ou Render | Deploy simples de Node + variável `DATABASE_URL` do Neon |

---

## 2. Pré-requisitos (fazer antes de abrir o Claude Code)

- [x] Criar projeto em console.neon.tech e copiar a connection string
- [x] Criar projeto no Google Cloud Console → ativar **Places API** e **Geocoding API** → gerar chave restrita por domínio/app
- [x] Criar bucket no Cloudflare R2 (ou Supabase Storage) para fotos de perfil
- [x] Rodar `flutter doctor` sem erros e `flutter config --enable-windows-desktop`
- [x] Ter conta no Railway/Render pronta (só necessário a partir da Fase 4)

---

## 3. Estrutura de pastas (MVC)

### Backend — `/server`
```
server/
  src/
    controllers/     # auth.controller.ts, users.controller.ts, interests.controller.ts, places.controller.ts
    routes/           # auth.routes.ts, users.routes.ts, interests.routes.ts, places.routes.ts
    services/          # regra de negócio (ex: interest.service.ts com a janela de 48h)
    middlewares/        # auth.middleware.ts (valida JWT), errorHandler.ts
    utils/
    server.ts
  prisma/
    schema.prisma
  .env
```

### Frontend — `/app`
```
app/
  lib/
    models/           # user_model.dart, instrument_model.dart, interest_model.dart, place_model.dart
    views/
      auth/            # login_screen.dart, register_screen.dart
      onboarding/       # onboarding_screen.dart (cards sequenciais)
      search/            # search_screen.dart, studio_card.dart, filter_sheet.dart
      interests/          # my_interests_screen.dart, participant_card.dart
      menu/                 # menu_screen.dart, my_data_screen.dart, favorites_screen.dart,
                             # security_screen.dart, preferences_screen.dart, delete_account_screen.dart
    controllers/        # auth_controller.dart, onboarding_controller.dart, search_controller.dart,
                          # interest_controller.dart, menu_controller.dart
    services/             # api_service.dart, auth_service.dart, places_service.dart, storage_service.dart
    widgets/                # componentes reutilizáveis (dropdown, slider de distância, cards)
    l10n/                     # app_pt.arb, app_en.arb, app_es.arb, app_de.arb
    utils/
    main.dart
```

---

## 4. Modelo de dados inicial (Prisma / Postgres)

```prisma
model User {
  id           String   @id @default(uuid())
  email        String   @unique
  passwordHash String
  nickname     String
  photoUrl     String?
  playsInBand  Boolean  @default(false)
  bandName     String?
  createdAt    DateTime @default(now())
  instruments  UserInstrument[]
  interests    Interest[]
  favorites    Favorite[]
}

model UserInstrument {
  id         String @id @default(uuid())
  userId     String
  instrument String // vocal, guitarra, violao, baixo, bateria, percussao, sopro, teclado_piano, outro
  level      String // iniciante, aprendendo, sei_me_virar, toco_bem, profissional
  user       User   @relation(fields: [userId], references: [id])
}

model Interest {
  id        String   @id @default(uuid())
  userId    String
  placeId   String   // Google Place ID
  placeName String
  date      DateTime
  time      String
  status    String   @default("active") // active | cancelled
  createdAt DateTime @default(now())
  user      User     @relation(fields: [userId], references: [id])
}

model Favorite {
  id        String @id @default(uuid())
  userId    String
  placeId   String
  placeName String
  user      User   @relation(fields: [userId], references: [id])
}
```

> Nota: a regra "só pode cancelar interesse até 48h antes" fica no `interest.service.ts` do backend, validando `date`/`time` no momento da requisição de cancelamento — não é uma constraint de banco.

---