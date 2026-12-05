# Exp_ColorSchaffTrendCycle

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2013-01-18T13:00Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/1426
- **Fichiers** : `exp_colorschafftrendcycle.mq5`, `smoothalgorithms.mqh`, `tradealgorithms.mqh`, `colorschafftrendcycle.mq5`

> Sistema de negociação baseado no indicador ColorSchaffTrendCycle.

## Description

Sistema de negociação baseado no indicador ColorSchaffTrendCycle. O sinal de negociação é formado após o fechamento da barra, quando há um rompimento nos níveis de sobercompra/sobrevenda do histograma.

Estes níveis são definidos nos parâmetros de entrada do Expert Advisor:

```
input int HighLevel=+60; //nível de sobrevenda
input int LowLevel=-60;  //nível de sobrecompra
```

Coloque o arquivo compilado ColorSchaffTrendCycle.ex5 em terminal\_data\_folder\MQL5\Indicators.

Logo abaixo encontramos os testes realizados com o Expert Advisor utilizando os parâmetros de entrada padrão. Stop Loss e Take Profit não foram utilizados durante os testes.

![Fig. 1. Gráfico com algumas operações de exemplo.](https://c.mql5.com/18/259/cTesterGraph__1.png "Fig. 1. Gráfico com algumas operações de exemplo.")

Fig. 1. Gráfico com algumas operações de exemplo.

Resultados do teste para o par USDCHF H4 em 2011:

![Fig. 2. Gráfico de resultados do teste](https://c.mql5.com/18/259/bTesterGraphReport__3.png "Fig. 2. Gráfico de resultados do teste")

Fig. 2. Gráfico de resultados do teste
