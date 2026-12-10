# Plano: Tratar Avisos de `source/target 8` no JDK 21

## Diagnóstico
Os avisos abaixo ocorrem porque o Maven está rodando sobre **JDK 21** enquanto os `pom.xml` usam `-source 1.8` e `-target 1.8`:
- `bootstrap class path not set in conjunction with -source 8` → o `javac` do JDK 21 compila usando as APIs do JDK 21 (não valida se alguma API do JDK 9+ vazou para um runtime JDK 8).
- `source/target value 8 is obsolete...` → o JDK 21 avisa que o alvo `8` é legado.

---

## Opções de Solução

### 1. Profile Maven com `<maven.compiler.release>8</maven.compiler.release>` (Recomendada)
Adicionar nos POMs pais (`sigct`, `sigct-backend`, `sigct-client`) e em `Objetos_BD`:
```xml
<profiles>
    <profile>
        <id>jdk9-plus-release</id>
        <activation>
            <jdk>[9,)</jdk>
        </activation>
        <properties>
            <maven.compiler.release>8</maven.compiler.release>
        </properties>
    </profile>
</profiles>
```
**Vantagens:**
- Quando o build roda em **JDK 9–21**, usa `--release 8` (valida contra a API oficial do JDK 8 via `ct.sym`, evitando vazamento de APIs do JDK 9–21 e eliminando `bootstrap class path not set`).
- Quando o build roda em **JDK 8**, o profile não é ativado e continua usando `source/target 1.8` normalmente (pois `--release` não existe no JDK 8).

*(Nota: se ainda aparecer o aviso `source value 8 is obsolete` em algum plugin ou caso queira silenciá-lo explicitamente no profile, pode-se complementar com `-Xlint:-options` apenas dentro do profile.)*

### 2. Apenas suprimir o aviso (`-Xlint:-options`)
Adicionar `<arg>-Xlint:-options</arg>` em `<compilerArgs>` no `maven-compiler-plugin`. Esconde os avisos, mas **não** valida a API do JDK 8.

---

## Verificação
- Executar `mvn -f src/Fontes/sigct/pom.xml clean test-compile` (e demais projetos) no JDK 21 confirmando a eliminação do aviso `bootstrap class path not set` e garantindo compatibilidade estrita com APIs do JDK 8.
