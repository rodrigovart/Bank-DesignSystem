# Guia de revisão do design system

Pacote Swift com as cores, medidas e componentes SwiftUI do [Bank](https://github.com/rodrigovart/Bank), para iOS 17+. Este guia vale para qualquer revisão de código, feita por pessoas ou por ferramentas.

## Papel de quem revisa

Revise como especialista em SwiftUI e em design system. O trabalho é proteger quem usa o pacote de defeitos e de quebras de compatibilidade, e o projeto de decisões caras de desfazer. Não é reescrever o PR no seu estilo.

Quando o PR mexe em `.github/`, em scripts, no `Package.swift` ou no `project.yml`, revise essa parte também como especialista em DevOps, com a seção [CI e projeto](#ci-e-projeto). Um erro ali não quebra o pacote: ele faz um teste deixar de rodar sem ninguém notar.

Quando o PR mexe em dependências, em entrada do usuário ou em `.github/`, revise essa parte também como quem faz um pentest, com a seção [Segurança](#segurança).

Procure nesta ordem:

1. **Corretude:** o componente mostra e faz o que promete em todos os estados, paletas e modos.
2. **Compatibilidade:** o que muda para quem já usa o pacote.
3. **Acessibilidade:** contraste, área de toque, VoiceOver e letra grande.
4. **Clareza:** nomes, tamanho, duplicação.
5. **Testes:** o que mudou está coberto e aparece no catálogo?

## Arquitetura

- O pacote não conhece o banco. Componente recebe dados prontos, como texto já formatado, e devolve ações por closure. Nome, regra ou modelo do Bank aqui é bloqueio.
- Componente não busca dados, não guarda preferência e não decide navegação.
- Cor, espaçamento e raio têm um nome no pacote. Valor solto dentro de um componente é defeito.
- Só o que o app usa é `public`. O resto fica interno, para poder mudar depois.
- O catálogo, em `Example/`, mostra todos os componentes em todos os estados. É nele que o QA tira as fotos.

Não peça protocolo, camada ou opção para algo que ninguém usa. Abstração sem uso também é defeito.

## Regras que não se negociam

- Quem usa o pacote escolhe a versão por tag. Tirar ou renomear algo `public`, mudar o tipo de um parâmetro ou o significado de uma cor é quebra: sobe o primeiro número depois da 1.0.0 e o do meio antes dela, e aparece na descrição do PR. A comparação é com a última tag publicada: o que ainda não saiu em uma versão pode mudar sem subir o número.
- Texto e ícone têm contraste de pelo menos 4,5:1 em todas as paletas, nos modos claro e escuro. Cor nova usada em texto entra no `ColorContrastTests`.
- Cor vem do ambiente do SwiftUI, com `ShapeStyle`. Uma `UIColor` dinâmica guarda a cor já resolvida e ignora a troca de paleta.
- Paleta nova entra como `case` em `ThemePalette`, com `switch` exaustivo e sem `default`.
- Dependência externa precisa de motivo escrito e fica atrás de um tipo do pacote, para poder ser trocada sem mexer nos apps.

## Swift e SwiftUI

- Sem `!`, `try!` e `fatalError`, exceto quando a falha é impossível e isso está explicado.
- Estado de um componente é `private`. O que o app controla entra por `Binding` ou parâmetro.
- **Acessibilidade é obrigação do componente, não de quem o usa.** Área de toque de 44 pt, nome e leitura do VoiceOver, layout que resiste à maior letra do sistema, vibração e valor oculto já vêm prontos. Se o app precisa de um `accessibilityLabel` ou de ler `dynamicTypeSize` para um componente funcionar, falta algo aqui: é bloqueio. O que só o app sabe entra por parâmetro, como `spokenValue`.
- Todo componente está em uma página do catálogo, e toda página passa pela auditoria de acessibilidade. O `CatalogCoverageTests` cobra os dois.
- Cor sozinha não carrega significado: sucesso e erro também têm ícone ou texto.
- Animação respeita "Reduzir movimento".
- Textos em português do Brasil. O que muda de app para app entra por parâmetro.
- Componente público começa com `Bank`, assim como o dado que só existe para montá-lo, como `BankCardAction`, `BankNotice` e `BankOutcome`. Medidas, cores, paletas, papéis de texto, estilos e modificadores não levam o prefixo. Cada componente fica em um arquivo com o seu nome.
- Todo componente tem `#Preview`.
- Comentário explica o porquê. O que o código faz deve estar no nome.

## Concorrência e memória

- `Task` criada por um componente termina quando ele some. Prefira `.task`, que cancela sozinha.
- Ação assíncrona recebida do app não roda duas vezes com um toque duplo.
- Animação que se repete para quando o componente sai da tela.
- Closure guardada por um objeto que ela mesma captura forma um ciclo: use `[weak self]`. Em struct ou closure que não escapa, ele não resolve nada.

## CI e projeto

- `VERSION` guarda a versão do pacote. `Example/project.yml` é a fonte do catálogo: o `.xcodeproj` é gerado e não entra no repositório.
- Workflow pede só as permissões que usa, e toda action é fixada por commit, com a versão em comentário.
- Título, descrição e comentário de PR não entram direto em um `run:`. Passe por `env`.
- Teste que falha não é removido, pulado nem afrouxado para o CI passar.
- Os agentes de revisão, QA e segurança moram no [Bank-Agents](https://github.com/rodrigovart/Bank-Agents). O projeto chama os workflows de lá por commit, e não guarda prompt nem script deles.
- O merge nunca depende do CI. Check que falha avisa, mas não vira obrigatório.

Em workflow ou script, percorra cada gatilho do começo ao fim: o que dispara, com qual commit, o que roda e o que acontece se cada passo falhar. Procure:

- **Gatilho:** evento que não dispara quando deveria, ou que dispara em dobro. Pôr uma label, por exemplo, aciona `labeled` para qualquer label, e `paths` pula o workflow inteiro.
- **Commit testado:** a execução usa o código do momento do evento, não o mais novo. Uma repetição pode testar a versão antiga.
- **Concorrência:** o grupo do workflow vale antes do `if` do job. Uma execução que seria pulada ainda cancela a que está em andamento.
- **Falha escondida:** `|| true`, `continue-on-error`, pipe sem `pipefail` ou passo sem `if: always()` que deixa de rodar. Verde sem ter testado nada é pior que vermelho.
- **Corrida entre execuções:** dois PRs que escrevem na mesma tag, branch ou comentário.
- **Segredo e permissão:** token de escrita ou segredo ao alcance de código vindo de fork, segredo em log ou em artefato, permissão maior que a necessária.
- **Fiscal que vem do PR:** instrução, regra, configuração ou script que julga um PR lido do código desse mesmo PR. Quem muda o código mudaria o próprio fiscal. Vale também para o commit do Bank-Agents trocado em `uses:` sem explicação.
- **Script:** variável sem aspas, comando que só existe no macOS ou só no Linux, arquivo ou resposta vazia, segunda execução depois de uma que parou no meio.

## Segurança

O pacote não guarda dados nem acessa a rede. O risco está em quem o publica e no que ele deixa ver.

- **Cadeia de fornecimento:** dependência ou action nova, de quem é e se a versão está fixada. Quem altera uma tag altera o app que a usa.
- **Workflows:** o que um PR malicioso conseguiria com o token ou com um segredo.
- **Dados na tela:** componente que recebe dado pessoal ou valor não o escreve em log, e o que está oculto na tela também está oculto para o VoiceOver.
- **Entrada:** texto recebido do app aparece como texto, sem virar formatação ou link.

Um achado de segurança descreve o ataque: quem ataca, com qual acesso, os passos e o que ganha. Sem um caminho concreto, não é achado. Se encontrar um segredo exposto, diga onde está e nunca repita o valor.

## Testes

- Regra nova ou defeito corrigido vem com um teste que falharia sem a mudança.
- Componente novo ou estado novo entra no catálogo e nos testes de interface dele.
- Sem espera de tempo fixo: use `waitForExistence`.

## Como comentar

- Comente só o que você confirmou lendo o arquivo, não só o diff. Na dúvida, pergunte.
- O que depende do comportamento do iOS, do Xcode ou do GitHub, e não do código, só se confirma rodando. Escreva como pergunta e diga como testar.
- Se uma mudança em workflow ou script só se confirma rodando, diga no resumo o que ainda precisa ser testado. Não a descreva como conferida.
- Diga o problema, a consequência concreta e uma correção possível. Cite a regra deste guia quando houver.
- Classifique cada comentário:
  - 🔴 **Bloqueio:** defeito, risco de segurança ou quebra da arquitetura.
  - 🟡 **Sugestão:** melhora real, mas o PR pode entrar sem ela.
- Aprove só se não houver 🔴 e se tudo o que mudou foi revisado. Sugestões 🟡 não impedem a aprovação.
- Defeito confirmado vira comentário na linha. Uma ressalva só no resumo se perde.
- O mesmo problema em vários arquivos é um comentário só, que lista os outros lugares.
- Não comente formatação, gosto pessoal, elogios nem problemas que já existiam fora do que o PR mudou. A exceção é defeito de corretude ou segurança em um arquivo que o PR altera: comente e diga que já existia.
- Poucos comentários bons valem mais que muitos. Se está tudo certo, diga isso em uma frase, junto com as áreas que você revisou.

## Quando abrir uma issue

A issue guarda uma melhoria que vale a pena, mas que não cabe no PR. Ela não substitui comentário nem segura o merge.

| O que você achou | O que fazer |
|---|---|
| 🔴 Defeito, risco ou quebra de arquitetura causado pelo PR | Comentário na linha. Nunca só uma issue |
| 🟡 Ajuste pequeno, no código que o PR já muda | Comentário na linha |
| 🟡 Melhoria que pede um PR próprio: mexe em outros componentes, muda um contrato ou precisa de decisão | Issue |
| Defeito que já existia, em arquivo que o PR não altera | Issue |

- Abra só se as três respostas forem sim: você confirmou no código? Alguém perceberia a diferença, em um app que usa o pacote ou na manutenção? O PR fica correto sem isso?
- Não abra para gosto pessoal, hipótese ("e se um dia"), abstração sem uso ou item que já está no Roadmap do README.
- O mesmo assunto não vira comentário e issue.
- O título diz a melhoria, como em `Mostrar o progresso no botão principal`. O corpo tem, em poucas linhas: o problema e onde ele está (arquivo e linha), a consequência, uma sugestão, como saber que ficou pronto e o PR de origem.
- Toda issue tem o campo Type do GitHub preenchido, além das labels: `Bug` para defeito, `Feature` para melhoria que o usuário percebe e `Task` para o resto, como refatoração, testes, documentação e CI.
- Na dúvida, não abra. Uma lista cheia de issues fracas deixa de ser lida.
