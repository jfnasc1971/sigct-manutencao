# ESTUDO PRELIMINAR DE MODERNIZAÇÃO TECNOLÓGICA DO SIGCT

A proposta considera a evolução da plataforma atual:

PostgreSQL 9.1 → PostgreSQL 16
JBoss EAP 6.4 → JBoss EAP 7.4
RichFaces 4.5.17 → PrimeFaces 8
Java 8 → Java 17

O levantamento identificou que o sistema possui 672 funções PL/pgSQL no esquema GCT, concentrando parte significativa das regras de negócio relacionadas a faturamento, indicadores, distribuição de custos e memória de cálculo.

Em função desse cenário, a principal recomendação é iniciar a modernização pela camada de banco de dados, acompanhada de um processo estruturado de homologação e comparação automática de resultados entre os ambientes PostgreSQL 9.1 e PostgreSQL 16, reduzindo riscos e garantindo a preservação do comportamento funcional do sistema.

O material anexo inclui inventário preliminar, matriz de riscos, plano de testes de regressão, proposta de comparador automatizado e roadmap inicial de modernização.