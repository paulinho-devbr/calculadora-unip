Esse é o README padrão que o Flutter cria automaticamente. Podemos substituir inteiro.

Pelo código que apareceu no seu print, já dá para ver que a calculadora trabalha com **NP1, NP2 e PIM**, usa os pesos `4 + 4 + 2`, calcula média e também tem `SharedPreferences` para persistência. Para não inventarmos funcionalidades, vou manter o README baseado no que sabemos do projeto.

Substitua tudo por:

# 🎓 Calculadora UNIP

Aplicativo desenvolvido em **Flutter** para facilitar o cálculo e o acompanhamento das médias acadêmicas de alunos da UNIP.

O projeto surgiu para substituir cálculos manuais de notas por uma ferramenta simples e rápida, permitindo acompanhar a situação das disciplinas ao longo do semestre.

## 📱 Funcionalidades

* Cadastro de disciplinas.
* Registro das notas **NP1**, **NP2** e **PIM**.
* Cálculo automático da média da disciplina.
* Cálculo utilizando os respectivos pesos das avaliações.
* Estimativa da média mesmo antes de todas as notas serem preenchidas.
* Acompanhamento da situação das disciplinas.
* Filtros para organizar disciplinas por situação.
* Armazenamento local dos dados.
* Interface desenvolvida com Flutter.

## 🧮 Cálculo da média

O aplicativo utiliza a seguinte fórmula:

```text
(NP1 × 4 + NP2 × 4 + PIM × 2) ÷ 10
```

Dessa forma, o aluno pode informar suas notas e acompanhar automaticamente sua média.

## 🛠️ Tecnologias utilizadas

* Flutter
* Dart
* Material Design
* SharedPreferences
* Git
* GitHub

## 💾 Armazenamento

Os dados utilizados pelo aplicativo são armazenados localmente no dispositivo utilizando **SharedPreferences**.

Isso permite manter as informações cadastradas mesmo após fechar o aplicativo.

## 🚀 Executando o projeto

É necessário ter o Flutter configurado no computador.

Clone o repositório:

```bash
git clone https://github.com/paulinho-devbr/calculadora-unip.git
```

Entre na pasta:

```bash
cd calculadora-unip
```

Instale as dependências:

```bash
flutter pub get
```

Execute:

```bash
flutter run
```

## 📸 Demonstração

### Tela inicial

![Tela inicial da Calculadora UNIP](assets/calculadora-home.jpeg)

### Disciplinas

![Tela de disciplinas da Calculadora UNIP](assets/calculadora-disciplinas.jpeg)

## 🤖 Desenvolvimento com apoio de IA

Este projeto foi desenvolvido com auxílio de ferramentas de Inteligência Artificial durante etapas como implementação, revisão de código, identificação de erros e exploração de soluções.

As decisões sobre funcionalidades, testes, ajustes e evolução do projeto foram realizadas durante o processo de desenvolvimento, utilizando a IA como ferramenta de apoio ao aprendizado e à programação.

## 🎯 Objetivo do projeto

Além de resolver uma necessidade prática durante a faculdade, este projeto foi utilizado para praticar conceitos de desenvolvimento de software, incluindo:

* desenvolvimento de interfaces com Flutter;
* programação em Dart;
* manipulação e validação de dados;
* persistência local;
* lógica de cálculo;
* gerenciamento de estado da interface;
* desenvolvimento de aplicações multiplataforma.

## 📌 Status

Projeto funcional, sujeito a melhorias e novas funcionalidades.

## 👨‍💻 Autor

**Paulo Henrique Ferreira Da Silva**

GitHub: [paulinho-devbr](https://github.com/paulinho-devbr)
