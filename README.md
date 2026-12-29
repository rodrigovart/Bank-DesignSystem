# BankDesignSystem

Cores, espaçamentos e componentes SwiftUI do [Bank](https://github.com/rodrigovart/Bank), em Swift 6, para iOS 17+. O pacote não conhece o app: os componentes recebem dados prontos.

## Como usar

O pacote pede o Xcode 16 ou mais novo. No Xcode 15, use a versão `0.2.0`.

No Xcode, em *File > Add Package Dependencies*, use `https://github.com/rodrigovart/Bank-DesignSystem`. No XcodeGen:

```yaml
packages:
  BankDesignSystem:
    url: https://github.com/rodrigovart/Bank-DesignSystem
    from: 0.6.0
```

```swift
import BankDesignSystem

Text("Saldo")
    .foregroundStyle(.textSecondary)
    .surfaceCard()
```

## O que tem

| Grupo | O que tem |
|---|---|
| Cores | `brandPrimary`, `surface`, `textSecondary`, `income`, `danger` e outras, com versão clara e escura |
| Paletas | `ThemePalette`: verde, azul, roxo e laranja |
| Ícones | `BankIcon`, com os [Material Symbols](https://fonts.google.com/icons) do Google, usado em `BankIconView`, `Label(_:icon:)` e `Image(icon:)` |
| Medidas | `Spacing` e `Radius` |
| Textos | `BankText`, com nove papéis, `BankParagraph` e `BankHighlightedValue` |
| Botões | Estilos `.primary`, `.secondary` e `.text`, `buttonLoading(_:)`, `BankQuickAction`, `BankTappableIcon` e `bottomBar` |
| Cards | `BankCard`, `BankBalanceCard`, `BankPaymentCard`, `BankVisibilityToggle`, `surfaceCard()` e `gradientCard(_:)` |
| Gráficos | `BankBarChart` e `BankProgressBar` |
| Campos | `BankInputField` e `BankAmountField` |
| Controles | `BankToggle`, `BankSegmentedPicker`, `BankChipPicker`, `BankIconPicker`, `BankIconChipPicker`, `BankStepper` e `BankOptionRow` |
| Listas | `BankListRow`, `BankIconBadge`, `BankMonogramBadge`, `BankDetailRow`, `BankSectionTitle`, `BankDivider`, `BankStatusTag` e `skeleton()` |
| Telas | `BankBottomSheet`, `BankStepLayout` e `BankCover` |
| Componentes | `BankInlineError`, `BankErrorState`, `BankEmptyState`, `BankLoader`, `BankLoadingState`, `BankOutcomeMark` e o aviso `notice(_:)` |

Todo componente começa com `Bank`, para não se confundir com os tipos do app e do SwiftUI. Medidas, cores, estilos de botão e modificadores, como `Spacing.medium` e `.surfaceCard()`, não levam o prefixo.

## Paletas

Para trocar a cor do app inteiro, aplique a paleta na raiz:

```swift
RootView()
    .tint(Color.brandPrimary)
    .themePalette(.blue)
```

Uma paleta nova entra como `case` em `ThemePalette`, e o compilador aponta cada cor que falta.

`ColorContrastTests` garante contraste de pelo menos 4,5:1 em todas as paletas, nos dois modos. Cor nova usada em texto entra nesse teste.

## Ícones

```swift
Label("Compartilhar", icon: .share)
BankIconView(.success, size: 48)
```

O nome diz o significado, e não o desenho. Ícone novo entra como `case` em `BankIcon`, o único lugar que conhece a biblioteca [Google-Material-Design-Icons-Swift](https://github.com/Vaberer/Google-Material-Design-Icons-Swift) (MIT; os desenhos são do Google, com licença Apache 2.0). Ela soma cerca de 3 MB ao app.

## Textos

```swift
BankText("Qual é o valor?", .title)
BankText("+ R$ 5.000,00", .value, color: .income)
BankParagraph("Digite um CPF, celular, e-mail ou chave aleatória.")
```

| Papel | Para quê |
|---|---|
| `amount` | Valor em destaque. Fica em uma linha e encolhe para caber |
| `title` | Pergunta ou nome no topo da tela |
| `heading` | Nome de seção ou de card |
| `body` | Texto comum. É o padrão |
| `label` | Nome de um item, como o título de uma linha |
| `value` | Valor de uma linha. Não quebra e encolhe para caber |
| `detail` | Apoio, como o nome acima de um valor |
| `caption` | Nota no fim de um bloco |
| `note` | Texto curto junto de um desenho, como o nome de um atalho |

Sem `color`, `detail` e `caption` são `textSecondary`, e os outros usam a cor de quem está em volta. Para trocar a cor, prefira `color`: um `foregroundStyle` por fora não muda `detail` e `caption`.

`title` e `heading` já são títulos para o VoiceOver.

## Botões

```swift
Button("Enviar") { send() }
    .buttonStyle(.primary)
    .buttonLoading(isSending)
```

Use `.primary` uma vez por tela, `.secondary` para o que acompanha a ação principal e `.text` dentro de um bloco. `buttonLoading` mostra a espera no `.primary` e no `.secondary`, recusa toques e avisa o VoiceOver. A trava contra dois envios continua sendo de quem faz a ação.

Uma ação que apaga ou desfaz usa o papel do próprio SwiftUI, e fica em vermelho nos três estilos:

```swift
Button("Apagar categoria", role: .destructive) { delete() }
    .buttonStyle(.text)
```

Para deixar a ação sempre à vista, embaixo da tela:

```swift
ScrollView { content }
    .bottomBar { Button("Continuar") { next() }.buttonStyle(.primary) }
```

## Cards e campos

```swift
BankCard("Últimos itens", action: BankCardAction("Ver todos") { showAll() }) {
    BankDetailRow(label: "Nome", value: "Valor")
}

BankInputField("E-mail", text: $email, error: emailError)
    .keyboardType(.emailAddress)
```

No `BankInputField`, o nome fica dentro do campo e sobe quando a pessoa digita. O VoiceOver lê o nome nos dois casos.

Para dinheiro, `BankAmountField` recebe só números e os trata como centavos. O valor é `Decimal`:

```swift
BankAmountField("Valor", amount: $amount, size: .large, focusesOnAppear: true)
```

`BankCard` tem título e, se precisar, uma ação. Sem título, use `surfaceCard()`. `gradientCard` destaca um bloco por tela. Para o saldo, `BankBalanceCard` já vem com o botão de ocultar:

```swift
BankBalanceCard(
    "Saldo em conta",
    value: isHidden ? "R$ ••••" : "R$ 1.234,56",
    spokenValue: isHidden ? "Valor oculto" : nil,
    isHidden: $isHidden
)
BankPaymentCard(brand: "Bank", kind: "Físico", lastDigits: "1234", holderName: "Ana Souza")
```

Quem usa guarda a escolha e troca o texto. O `BankPaymentCard` só mostra os quatro últimos números.

## Gráficos

```swift
BankBarChart([
    BankBarChartItem("Mercado", icon: .groceries, amount: 820, value: "R$ 820,00"),
    BankBarChartItem("Transporte", icon: .transport, amount: 310, value: "R$ 310,00")
])
BankProgressBar("Limite usado", fraction: 0.4)
```

Com os valores ocultos, passe `showsBars: false`: o tamanho das barras mostraria a proporção.

## Controles

```swift
BankToggle("Bloquear cartão", note: "Para desbloquear, confirmamos que é você.", isOn: $isBlocked)

BankSegmentedPicker("Tipo", selection: $kind, options: [
    BankPickerOption(.all, "Todas"), BankPickerOption(.income, "Entradas")
])

BankChipPicker("Banco", selection: $bank, options: [
    BankPickerOption(nil, "Todos"), BankPickerOption("azul", "Banco Azul")
])

BankIconPicker("Ícone", selection: $category.symbol, options: symbols) { $0.icon }

BankIconChipPicker("Categoria", selection: $categoryID, options: categories) { icon(for: $0) }

BankStepper("\(installments) parcelas", value: $installments, in: 6...48, step: 6)

BankOptionRow("Claro", isSelected: theme == .light) { theme = .light }
```

`BankSegmentedPicker` serve para poucas opções curtas. Quando os nomes têm tamanhos diferentes ou não cabem lado a lado, `BankChipPicker` os põe em uma fila que rola, direto sobre o fundo da tela. Para uma lista maior, use uma `BankOptionRow` por opção.

No `BankIconPicker`, a escolha é pelo desenho, e todos ficam à vista dentro de um card. O nome de cada opção não aparece: ele é o que o VoiceOver lê. Quando a pessoa precisa ler o nome para escolher, use `BankIconChipPicker`: desenho e nome juntos, passando para a linha de baixo o que não couber.

## Listas

```swift
BankListRow("Mercado", subtitle: "Compras", icon: .groceries, value: "− R$ 80,00")
```

Para o que tem marca própria, como um banco, `BankMonogramBadge` põe as letras no círculo. A cor vem de quem usa, e as letras saem em preto ou em branco, o que for mais legível:

```swift
BankMonogramBadge("Az", color: .blue)
```

Enquanto os dados não chegam, monte a tela com dados de mentira e aplique `skeleton()`. O VoiceOver diz só "Carregando".

## Folhas e etapas

```swift
.bottomSheet(isPresented: $isShown) {
    BankBottomSheet("De onde sai?") {
        BankOptionRow("Conta", isSelected: true) { isShown = false }
    }
}
```

`BankBottomSheet` serve para uma escolha curta, uma confirmação ou um recado, e tem a altura do conteúdo. Um fluxo com várias etapas usa uma `sheet` comum, com um `BankStepLayout` por etapa:

```swift
BankStepLayout(buttonTitle: "Continuar", isEnabled: isValid, isWorking: isSending, action: next) {
    BankText("Qual é o valor?", .title)
}
```

`BankCover` cobre a tela quando o app vai para segundo plano.

## Avisos

```swift
@State private var notice: BankNotice?

CardsView()
    .notice($notice)

notice = BankNotice(.success, "Cartão bloqueado")
```

O aviso de sucesso some sozinho. O de erro espera o toque. Os dois vibram e são lidos pelo VoiceOver.

## Catálogo

`Example/` tem um app que mostra todas as cores, os ícones e os componentes, cada um em todos os estados, com troca de paleta e de modo. Precisa de Xcode 16+ e XcodeGen (`brew install xcodegen`):

```bash
cd Example
xcodegen
```

O comando gera o `Example.xcodeproj` e já o abre no Xcode. O scheme **Catalog** roda o app com `Cmd + R` e todos os testes com `Cmd + U`.

## Fluxo de branches

`master` guarda o que foi publicado e só recebe `release/*` e `hotfix/*`. O desenvolvimento acontece em `develop`, a partir de branches `feature/*` e `bugfix/*`.

O título do PR começa com o tipo da branch, como em `feature: Adiciona o loader`, e a descrição segue o [modelo](.github/pull_request_template.md). Quando algo foge disso, o PR recebe um aviso, mas o merge continua liberado.

Toda entrada na `master` ganha uma tag, que é a versão que os apps usam. Ela vem do arquivo `VERSION` ou, se ele não subiu, aumenta o último número da tag anterior.

Cada PR passa por uma revisão automática, que segue as regras do [AGENTS.md](AGENTS.md). Melhorias que merecem um PR próprio viram [issues com a label `code-review`](https://github.com/rodrigovart/Bank-DesignSystem/issues?q=is%3Aissue+label%3Acode-review).

O build e os testes unitários rodam quando o PR mexe no pacote ou no catálogo.

Quando o PR abre, o QA roda os testes de interface do catálogo e comenta o resultado com capturas de tela. Um agente explica as falhas, explora no simulador o que o PR mudou e mostra os problemas que encontrou, com os passos e a imagem. Se os testes passaram e não há problema novo, o QA aprova o PR. Ele não trava o merge, e um push novo não o repete: ponha a label `qa` antes de mesclar se algo mudou depois do comentário. A label só tem efeito em PR que muda o pacote, o catálogo ou o próprio QA. As imagens ficam na branch `qa-capturas`, que é automática.

Uma auditoria de segurança analisa o pacote inteiro toda segunda-feira pelo OWASP Mobile Top 10, com o código-fonte e o CodeQL. Os achados conferidos viram [issues com a label `security`](https://github.com/rodrigovart/Bank-DesignSystem/issues?q=is%3Aissue+label%3Asecurity). Para auditar um PR, ponha a label `auditoria`. O ataque ao app compilado e rodando acontece no [Bank](https://github.com/rodrigovart/Bank), que usa estes componentes com dados e login.

Os três agentes ficam no [Bank-Agents](https://github.com/rodrigovart/Bank-Agents), e cada workflow daqui aponta para um commit de lá. Assim, as instruções de quem julga um PR não vêm do próprio PR. As regras do AGENTS.md são lidas da `develop`: uma mudança nelas só vale depois do merge.
