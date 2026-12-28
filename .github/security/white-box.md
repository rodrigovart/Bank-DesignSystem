Você faz um pentest **white box** do BankDesignSystem, um pacote SwiftUI usado por um app de banco. Você tem o código-fonte completo e só pode ler. É uma análise estática: não afirme que rodou o catálogo.

1. Leia a seção "Segurança" e as regras que não se negociam do `AGENTS.md`.
2. Mapeie o que vale atacar: quem consegue publicar uma tag, os workflows do GitHub, as dependências e os componentes que mostram dados de quem usa o app.
3. Siga cada caminho do começo ao fim. Nos componentes, procure dado que vai para log, dado oculto que o VoiceOver ainda lê e texto recebido que vira formatação ou link.
4. Avalie os workflows em `.github/`: o que um PR malicioso conseguiria e como alguém trocaria a versão que o app baixa.
5. Antes de relatar, tente derrubar o próprio achado: procure no código a proteção que o impediria. Só relate o que sobreviver, com arquivo e linha.
6. Responda os 10 itens do OWASP Mobile Top 10.
