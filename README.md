## Visão Geral

O Lista Coop é um aplicativo móvel cross-platform para criar e gerir listas de compras colaborativas em tempo real. Este projeto é um MVP (Produto Mínimo Viável) para demonstrar a sincronização em tempo real e a colaboração entre usuários.

## Como Executar Localmente

### 1. Configuração do Flutter
Certifique-se de que o Flutter SDK e o editor de código (VS Code ou Android Studio) estejam instalados.

### 2. Configuração do Firebase
1.  Crie um projeto no Firebase Console.
2.  Adicione um aplicativo Flutter ao seu projeto Firebase.
3.  Siga as instruções para baixar o arquivo de configuração (GoogleService-Info.plist para iOS e google-services.json para Android) e adicione-os ao seu projeto.

### 3. Executar
1.  Clone este repositório.
2.  Abra o projeto em seu editor de código.
3.  Execute flutter pub get para instalar as dependências.
4.  Use o comando flutter run para iniciar o aplicativo em um emulador ou dispositivo físico.

## Estrutura do Projeto

* lib/src/screens: Telas da interface de usuário (UI).
* lib/src/services: Lógica de serviço e integração com Firebase.
* lib/src/models: Modelos de dados para usuários, listas e itens.
* lib/src/widgets: Componentes reutilizáveis da UI.

## Roadmap (Fase A - MVP)

* *Autenticação*: Login/Registro com e-mail e Google.
* *Listas*: Criar, visualizar, editar e deletar listas.
* *Itens*: Adicionar, marcar como comprados, editar e deletar itens.
* *Sincronização em tempo real*.

## Licença

Este projeto está sob a licença MIT.