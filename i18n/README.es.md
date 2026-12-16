[English](../README.md) · [Português (Brasil)](../i18n/README.pt-BR.md) · **Español**

[![Swift Package Manager](https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package/actions/workflows/build_and_test_packages.yml/badge.svg?branch=main)](https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package/actions/workflows/build_and_test_packages.yml)

# EasyFeatureFlag

Consulta feature flags booleanas en Swift y prueba ambos caminos con valores locales.

```swift
let useNewCheckout = flags.isOn("new-checkout")
let showRecommendations = flags.isOn("recommendations", default: true)
```

## Descripción general

**EasyFeatureFlag** define el protocolo `FeatureFlag`. **EasyPostHogFeatureFlag** consulta la instancia compartida del [SDK de PostHog](https://github.com/PostHog/posthog-ios). La app elige la implementación y la inyecta en cada funcionalidad.

### ✨ Características

- Lectura síncrona del último valor disponible, incluido el valor en caché.
- Valor predeterminado por flag, con `false` si se omite.
- Pruebas y vistas previas sin conexión con una implementación en memoria.

## ¿Por qué usar EasyFeatureFlag?

### Acceso directo al SDK

```swift
import PostHog

struct Checkout {
    var usesNewCheckout: Bool {
        PostHogSDK.shared.isFeatureEnabled("new-checkout", defaultValue: false)
    }
}
```

### Con EasyFeatureFlag

```swift
import EasyFeatureFlag

struct Checkout {
    let flags: any FeatureFlag

    var usesNewCheckout: Bool {
        flags.isOn("new-checkout")
    }
}
```

Ahora el módulo de compra solo depende del protocolo. Cada prueba puede elegir la experiencia de compra sin configurar un SDK global.

## Instalación

### Swift Package Manager

En Xcode, añade `https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package.git` como dependencia a partir de la versión `0.1.0`. Vincula `EasyFeatureFlag` a los módulos de negocio y añade `EasyPostHogFeatureFlag` a la app. Vincula `PostHog` al target que configura el SDK.

Para usar Swift Package Manager, añade estas dependencias a `Package.swift`.

```swift
dependencies: [
    .package(url: "https://github.com/PaoloProdossimoLopes/easy-feature-flag-swift-package.git", from: "0.1.0"),
    .package(url: "https://github.com/PostHog/posthog-ios.git", from: "4.5.10", traits: [])
]
```

Si la app ya usa PostHog, reutiliza la dependencia en una versión 4.x a partir de la 4.5.10 y conserva las funciones habilitadas. El ejemplo omite las funciones opcionales del SDK.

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

### Agentes de programación

La [guía para agentes](../skills/easy-feature-flag-swift-package-guide/SKILL.md) indica qué dependencia usar en los módulos y en la raíz de composición de la app. Desde el proyecto consumidor, ejecuta

```sh
npx skills add PaoloProdossimoLopes/easy-feature-flag-swift-package --skill easy-feature-flag-swift-package-guide
```

Para la instalación manual, copia la [carpeta de la skill](../skills/easy-feature-flag-swift-package-guide/) en `.agents/skills/`. Instala el paquete Swift por separado.

## Ejemplos

### Inicio de la app

Configura PostHog una sola vez con el token del proyecto y el host de tu región. Si la app ya configura el SDK, omite la llamada de configuración.

```swift
import EasyFeatureFlag
import EasyPostHogFeatureFlag
import PostHog

let config = PostHogConfig(projectToken: "YOUR_PROJECT_TOKEN", host: "https://us.i.posthog.com")
PostHogSDK.shared.setup(config)

let flags: any FeatureFlag = EasyPostHogFeatureFlag()
let checkout = Checkout(flags: flags)
```

### Elección del valor predeterminado

| Valor actual | `isOn(key)` | `isOn(key, default: true)` |
| --- | --- | --- |
| `true` | `true` | `true` |
| `false` | `false` | `false` |
| No disponible | `false` | `true` |

El valor predeterminado se aplica cuando el SDK no está configurado, la clave no existe o todavía no se ha cargado ningún valor. PostHog considera activa una variante de texto no vacía. La lectura es inmediata. Para actualizar la pantalla tras la carga, observa `PostHogSDK.shared.onFeatureFlags` en la app y vuelve a consultar la flag.

### Pruebas sin conexión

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

Importa en el target de pruebas el módulo que define `Checkout`. Ejecuta `swift test` en la raíz del paquete. Las pruebas no requieren credenciales de PostHog.

## Plataformas compatibles

- iOS 15+, macOS 12+, tvOS 15+, watchOS 10+, visionOS 1+
- Swift 6.4+

## Autor

Creado por [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes)
