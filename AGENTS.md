## Comandos

- Para validar sempre use o comando `swift test` para compilar e executar os testes do projeto

## Estrutura

```md
Sources/
  |_ EasyFeatureFlag/ <!-- Modulo de interface (shallow) -->
  |_ EasyPostHogFeatureFlag/ <!-- Modulo de implementaçao concreta (deep) -->
Tests/
  |_ EasyPostHogFeatureFlagTests/ <!-- Onde os testes do modulo de implementaçao concreta vivem e que replicam a mesma estrutura que o modulo de implementaçao (como um espelho) -->
```
