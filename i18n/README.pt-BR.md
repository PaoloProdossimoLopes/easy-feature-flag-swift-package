[English](../README.md) · **Português (Brasil)** · [Español](../i18n/README.es.md)

[![Swift Package Manager](https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package/actions/workflows/build_and_test_packages.yml/badge.svg?branch=main)](https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package/actions/workflows/build_and_test_packages.yml)

# EasyFeatureFlag

Consulte feature flags booleanas em Swift e teste os dois caminhos com valores locais.

```swift
let useNewCheckout = flags.isOn("new-checkout")
let showRecommendations = flags.isOn("recommendations", default: true)
```

## Visão geral

**EasyFeatureFlag** define o protocolo `FeatureFlag`. **EasyPostHogFeatureFlag** consulta a instância compartilhada do [SDK do PostHog](https://github.com/PostHog/posthog-ios). O app escolhe a implementação e a injeta em cada funcionalidade.

### ✨ Recursos

- Leitura síncrona do último valor disponível, inclusive em cache.
- Valor padrão por flag, com `false` quando o padrão é omitido.
- Testes e previews offline com uma implementação em memória.

## Por que usar o EasyFeatureFlag?

### Acesso direto ao SDK

```swift
import PostHog

struct Checkout {
    var usesNewCheckout: Bool {
        PostHogSDK.shared.isFeatureEnabled("new-checkout", defaultValue: false)
    }
}
```

### Com EasyFeatureFlag

```swift
import EasyFeatureFlag

struct Checkout {
    let flags: any FeatureFlag

    var usesNewCheckout: Bool {
        flags.isOn("new-checkout")
    }
}
```

Agora o módulo de checkout depende apenas do protocolo. Cada teste pode escolher a experiência de compra sem configurar um SDK global.

## Instalação

### Swift Package Manager

No Xcode, adicione `https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package.git` como dependência a partir da versão `0.1.0`. Vincule `EasyFeatureFlag` aos módulos de negócio e adicione `EasyPostHogFeatureFlag` ao app. Vincule `PostHog` ao target que configura o SDK.

Para usar o Swift Package Manager, adicione estas dependências ao `Package.swift`.

```swift
dependencies: [
    .package(url: "https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package.git", from: "0.1.0"),
    .package(url: "https://github.com/PostHog/posthog-ios.git", from: "4.5.10", traits: [])
]
```

Se o app já usa o PostHog, reutilize a dependência em uma versão 4.x a partir da 4.5.10 e mantenha os recursos habilitados. O exemplo dispensa os recursos opcionais do SDK.

```swift
.executableTarget(
    name: "App",
    dependencies: [
        .product(name: "EasyFeatureFlag", package: "easy-feature-flag-swift-package"),
        .product(name: "EasyPostHogFeatureFlag", package: "easy-feature-flag-swift-package"),
        .product(name: "PostHog", package: "posthog-ios")
    ]
)
```

### Agentes de programação

O [guia para agentes](../skills/easy-feature-flag-swift-package-guide/SKILL.md) indica qual dependência usar nos módulos e na composition root do app. No projeto consumidor, execute

```sh
npx skills add PaoloProdossimoLopes/easy-feature-flag-swift-package --skill easy-feature-flag-swift-package-guide
```

Para instalar manualmente, copie a [pasta da skill](../skills/easy-feature-flag-swift-package-guide/) para `.agents/skills/`. Instale o pacote Swift separadamente.

## Exemplos

### Inicialização do app

Configure o PostHog uma vez com o token do projeto e o host da sua região. Se o app já configura o SDK, pule a chamada de configuração.

```swift
import EasyFeatureFlag
import EasyPostHogFeatureFlag
import PostHog

let config = PostHogConfig(projectToken: "YOUR_PROJECT_TOKEN", host: "https://us.i.posthog.com")
PostHogSDK.shared.setup(config)

let flags: any FeatureFlag = EasyPostHogFeatureFlag()
let checkout = Checkout(flags: flags)
```

### Escolha do valor padrão

| Valor atual | `isOn(key)` | `isOn(key, default: true)` |
| --- | --- | --- |
| `true` | `true` | `true` |
| `false` | `false` | `false` |
| Indisponível | `false` | `true` |

O valor padrão se aplica quando o SDK não está configurado, a chave não existe ou nenhum valor foi carregado. O PostHog considera ativa uma variante de texto não vazia. A leitura é imediata. Para atualizar a tela após o carregamento, observe `PostHogSDK.shared.onFeatureFlags` no app e consulte a flag novamente.

### Testes offline

```swift
import EasyFeatureFlag
import Testing

struct LocalFlags: FeatureFlag {
    let values: [String: Bool]

    func isOn(_ key: String, default value: Bool) -> Bool {
        values[key] ?? value
    }
}

@Test func checkoutUsesTheConfiguredFlag() {
    let flags = LocalFlags(values: ["new-checkout": true])
    let sut = Checkout(flags: flags)

    #expect(sut.usesNewCheckout == true)
}
```

Importe no target de testes o módulo que define `Checkout`. Execute `swift test` na raiz do pacote. Os testes dispensam credenciais do PostHog.

## Plataformas compatíveis

- iOS 15+, macOS 12+, tvOS 15+, watchOS 10+, visionOS 1+
- Swift 6.4+

## Autor

Criado por [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes)
