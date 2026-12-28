# BankDesignSystem

Cores, espaçamentos e componentes SwiftUI do [Bank](https://github.com/rodrigovart/Bank), para iOS 17+. O pacote não conhece o app: os componentes recebem dados prontos.

## Como usar

No Xcode, em *File > Add Package Dependencies*, use `https://github.com/rodrigovart/Bank-DesignSystem`. No XcodeGen:

```yaml
packages:
  BankDesignSystem:
    url: https://github.com/rodrigovart/Bank-DesignSystem
    from: 0.1.0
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
| Medidas | `Spacing` e `Radius` |
| Componentes | `PrimaryButtonStyle`, `QuickAction`, `DetailRow`, `InlineError`, `ErrorStateView` |

## Paletas

Para trocar a cor do app inteiro, aplique a paleta na raiz:

```swift
RootView()
    .tint(Color.brandPrimary)
    .themePalette(.blue)
```

Uma paleta nova entra como `case` em `ThemePalette`, e o compilador aponta cada cor que falta.

`ColorContrastTests` garante contraste de pelo menos 4,5:1 em todas as paletas, nos dois modos. Cor nova usada em texto entra nesse teste.

## Fluxo de branches

`master` guarda o que foi publicado e só recebe `release/*` e `hotfix/*`. O desenvolvimento acontece em `develop`, a partir de branches `feature/*` e `bugfix/*`.

O título do PR começa com o tipo da branch, como em `feature: Adiciona o loader`, e a descrição segue o [modelo](.github/pull_request_template.md). Quando algo foge disso, o PR recebe um aviso, mas o merge continua liberado.

Toda entrada na `master` ganha uma tag, que é a versão que os apps usam. Ela vem do arquivo `VERSION` ou, se ele não subiu, aumenta o último número da tag anterior.

Cada PR passa por uma revisão automática, que segue as regras do [AGENTS.md](AGENTS.md). Melhorias que merecem um PR próprio viram [issues com a label `code-review`](https://github.com/rodrigovart/Bank-DesignSystem/issues?q=is%3Aissue+label%3Acode-review).
