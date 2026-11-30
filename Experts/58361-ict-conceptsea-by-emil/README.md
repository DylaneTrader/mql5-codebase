# ICT_conceptsEA by Emil

- **Catégorie** : Experts
- **Auteur** : [Emil Paul Jacob](https://www.mql5.com/en/users/ephemeraljacob)
- **Publié** : 2025-04-17T16:26Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/58361
- **Fichiers** : `StellarLite_ICT_EA.mq5`

> Takes trades based on ICT silverbullet and 2022 model with trailing stops and partials, also keeps entry according to OTE, and risk minimal. It works in a small time window of silver bullet especially NY session, and if no trade found, 2022 model and fibonacci OTE jumps in to get a trade. But entry is so only after confirmation with these models being there, hence trades will be less for minimal drawdown and high winrate. To know more about these strategies, you may visit Inner Circle Trader YouTube channel.

## Description

* Entries based on silverbullet concept by ICT and 2022 mentorship model
* risk can be changed, default is 0.25%
* Partials taking is included along with trailing stop loss after tp 2.
