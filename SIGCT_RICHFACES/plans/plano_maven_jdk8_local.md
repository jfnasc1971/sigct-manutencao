# Plano: Configurar Maven para usar `/projetos/lib/jvm/jdk1.8`

## Diagnóstico
- JDK alvo verificado: **Java `1.8.0_421-b09`** em `/projetos/lib/jvm/jdk1.8`.
- Maven instalado: **Apache Maven `3.10.2`** em `/projetos/opt/apache-maven` (compilado para JDK 8).
- Atualmente não existe `~/.mavenrc` nem `toolchains.xml`, então o `mvn` herda o JDK 21 padrão do sistema.

---

## Alteração Planejada
Criar o arquivo `~/.mavenrc` com:
```sh
export JAVA_HOME="/projetos/lib/jvm/jdk1.8"
```

### Por que `~/.mavenrc`?
- É lido automaticamente pelo executável `mvn` antes de subir a JVM.
- Faz o Maven `3.10.2` rodar nativamente sobre o **JDK `1.8.0_421`**, eliminando os avisos de `bootstrap class path not set` e `source/target value 8 is obsolete` **sem alterar nenhum `pom.xml`**.
- Não altera o `java` global do sistema operacional (que continua em JDK 21 para outras ferramentas).

---

## Verificação
1. Executar `mvn --version` e confirmar `Java version: 1.8.0_421` e `runtime: /projetos/lib/jvm/jdk1.8/jre`.
2. Executar `mvn -f src/Objetos_BD/pom.xml clean test-compile` e `mvn -f src/Fontes/sigct/pom.xml clean test` confirmando **`BUILD SUCCESS`** e **0 avisos** de `obsolete` / `bootstrap class path`.
