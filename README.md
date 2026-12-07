# Cinema App — CRUD de Filmes (Flutter + API REST)

**Aluna:** Ana Clara Nery e Mello Figueiredo  
**Disciplina:** CMP2304 — Tecnologia de Construção de Software I — Prova P4 (Prova Individual 03, tema Cinema)

## Enunciado

Desenvolva um aplicativo Flutter para gerenciar filmes no contexto de Cinema. A aplicação deverá consumir uma API REST já disponível e executar as quatro operações CRUD (listar, cadastrar, alterar e excluir) sobre o recurso "filme".

- Campos: Título (`titulo`: String), Gênero (`genero`: String) e Duração (`duracao`: int). O `id` é gerado pela API.
- `GET /filmes` → lista | `POST /filmes` → cadastra | `PUT /filmes/:id` → atualiza | `DELETE /filmes/:id` → remove
- Requisitos: listar os três campos; cadastrar via formulário (POST); editar com formulário pré-preenchido (PUT); excluir com confirmação (DELETE); atualizar a listagem após cada operação e informar erro quando a API falhar.

## URL-base da API

| Ambiente | URL |
|---|---|
| Emulador Android (detectado automaticamente) | `http://10.0.2.2:3000/filmes` |
| Web / Windows / iOS Simulator | `http://localhost:3000/filmes` |
| Dispositivo físico ou outra URL | `flutter run --dart-define=API_URL=http://<IP-da-máquina>:3000/filmes` |

A lógica fica em `baseUrl`, em `lib/services/filme_service.dart`.

## Como executar

1. Com a API do professor rodando na porta 3000:
   ```bash
   flutter pub get
   flutter run
   ```
2. **Android:** como a API usa HTTP (sem TLS), o `android/app/src/main/AndroidManifest.xml` precisa ter
   `android:usesCleartextTraffic="true"` na tag `<application>` (já incluído neste repositório).

### Executar no GitHub Codespaces (Web)

```bash
git clone https://github.com/flutter/flutter.git -b stable --depth 1 ~/flutter
export PATH="$HOME/flutter/bin:$PATH"
flutter config --enable-web
flutter pub get

# Com a API rodando na porta 3000 do Codespace, deixe a porta pública:
gh codespace ports visibility 3000:public -c $CODESPACE_NAME
API="https://${CODESPACE_NAME}-3000.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}/filmes"
flutter run -d web-server --web-port 8080 --web-hostname 0.0.0.0 --dart-define=API_URL=$API
```

Abra a porta 8080 pela aba **Ports**.

## Estrutura

```
lib/
├── main.dart                     # MaterialApp
├── models/filme.dart             # Modelo + fromJson/toJson
├── services/filme_service.dart   # GET / POST / PUT / DELETE (package http)
└── screens/
    ├── lista_filmes_page.dart    # Listagem, exclusão com confirmação, tratamento de erro
    └── form_filme_page.dart      # Cadastro/edição com validação
```

## Funcionalidades

- Lista com título, gênero e duração; pull-to-refresh e botão de recarregar
- Cadastro (botão +) e edição (toque no item ou ícone de lápis) com formulário validado
- Exclusão com diálogo de confirmação
- Listagem recarregada após cadastrar, editar ou excluir
- Mensagens de erro (SnackBar + tela de "Tentar novamente") quando a API falha
