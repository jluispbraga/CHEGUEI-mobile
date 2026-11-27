# CHEGUEI Mobile App (`CHEGUEI-mobile`)

Aplicativo móvel desenvolvido em **Flutter** para registro de ponto eletrônico, consulta de jornadas e espelho de ponto pelos colaboradores do ecossistema **CHEGUEI**.

---

## 📌 Visão Geral

O **CHEGUEI-mobile** oferece uma interface intuitiva e responsiva para que funcionários registrem seus horários de entrada, intervalo e saída, além de acompanharem seus relatórios de horas trabalhadas e saldo de jornada em tempo real.

---

## 🚀 Tecnologias Utilizadas

- **Flutter 3.x** / **Dart 3.x**
- **Material Design 3**
- **HTTP Package** (Comunicação com `CHEGUEI-api`)
- **Shared Preferences** (Persistência de sessão local)
- **Intl** (Formatação de datas e moeda local pt_BR)
- **Flutter Test** (Testes de widgets e unidade)

---

## ✨ Funcionalidades Principais

1. **Autenticação & Login de Funcionário**: Login seguro integrado à API central com armazenamento de token e dados de sessão.
2. **Registro de Batida de Ponto**: Tela interativa para registro instantâneo com geolocalização / confirmação de horário.
3. **Espelho de Ponto & Histórico**: Visualização gráfica e em lista de marcações diárias, saldo de horas e faltas/ausências.
4. **Perfil do Colaborador**: Exibição dos dados cadastrais e vínculo corporativo.

---

## 📂 Arquitetura do Projeto

```text
CHEGUEI-mobile/
├── lib/
│   ├── main.dart               # Ponto de entrada da aplicação Flutter
│   ├── app_config.dart         # Configuração de temas e parâmetros globais
│   ├── models/                 # Modelos de dados (Employee, EmployeeBeat, PaginatedResult)
│   ├── screens/                # Telas (Login, Home, Espelho de Ponto, Perfil)
│   └── services/               # Serviços de API (api_service.py) e Sessão
├── test/                       # Testes automatizados (widget_test.dart)
├── pubspec.yaml                # Dependências do projeto Flutter
└── .env                        # Variáveis de ambiente (URL da API)
```

---

## ⚙️ Como Configurar e Executar

### Pré-requisitos
- Flutter SDK instalado e configurado
- Emulador Android/iOS ou dispositivo físico conectado

### Passo a Passo

1. **Acessar a pasta do subprojeto**:
   ```bash
   cd CHEGUEI-mobile
   ```

2. **Instalar dependências**:
   ```bash
   flutter pub get
   ```

3. **Endereço da API**:
   O endereço é definido no build, com `--dart-define=API_BASE_URL=...` (padrão: `http://127.0.0.1:8000/api`):
   ```bash
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api            # Emulador Android
   flutter build apk --release --dart-define=API_BASE_URL=https://<api>/api   # APK de produção
   ```

4. **Executar o aplicativo**:
   ```bash
   flutter run
   ```

---

## 🧪 Testes Automatizados

Para executar os testes de widgets e integração do Flutter:

```bash
flutter test
```

---

## 📜 Conformidade Constitucional

Este projeto respeita os alinhamentos de contrato multi-plataforma (**Princípio IV** da [Constituição CHEGUEI](file:///.specify/memory/constitution.md)), consumindo os schemas REST versionados disponibilizados pelo `CHEGUEI-api`.
