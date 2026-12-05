# Resonance Hunter

- **Catégorie** : Experts
- **Auteur** : [Nikolay Kositsin](https://www.mql5.com/en/users/godzilla)
- **Publié** : 2011-11-25T12:05Z
- **Mis à jour** : 2026-09-15T12:52Z
- **Source** : https://www.mql5.com/en/code/452
- **Fichiers** : `exp_resonancehunter.mq5`, `multistochastic.mq5`, `multistochastic_exp.mq5`

> Multi-currency Expert Advisor that analyze resonance events at related financial assets.

## Description

Considering correlations between different financial assets is not a new idea and it would be interesting to create the algorithm based on the analysis of such regularities.

Here we present the multi-currency trading robot inspired by the article of Vasily Yakimkin "[Resonances - a New Class of Technical Indicators](http://www.spekulant.ru/archive/Rezonansy_novyj_klass_tehnicheskih_indikatorov0418.html "http://www.spekulant.ru/archive/Rezonansy_novyj_klass_tehnicheskih_indikatorov0418.html")" published in the "Currency Speculator" magazine ([№04 (part 1)](http://www.spekulant.ru/archive/Rezonansy_novyj_klass_tehnicheskih_indikatorov0418.html "http://www.spekulant.ru/archive/Rezonansy_novyj_klass_tehnicheskih_indikatorov0418.html") and [№05 (part 2)](http://www.spekulant.ru/archive/Rezonansy_novyj_klass_tehnicheskih_indikatorov.html "http://www.spekulant.ru/archive/Rezonansy_novyj_klass_tehnicheskih_indikatorov.html") in Russian).

In few words, the idea of this method is as follows. For example, to analyze the EUR/USD market we may use not only the readings of any indicator concerning this asset but also the readings of the same indicator concerning the related assets - EUR/JPY and USD/JPY.

Multistochastic\_exp custom indicator is used in this trading robot to get trading signals. The indicator calculates its values based on [Stochastic oscillator](https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so "https://www.metatrader5.com/en/terminal/help/indicators/oscillators/so").

Detailed description of this Expert Advisor can be found in the article ["Creating](/en/articles/105) [an Expert Advisor, which Trades on a Number of Instruments](/en/articles/105)".
