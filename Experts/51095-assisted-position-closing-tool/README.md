# Assisted position closing tool

- **Catégorie** : Experts
- **Auteur** : [Ling Yang](https://www.mql5.com/en/users/yangou)
- **Publié** : 2025-10-08T12:58Z
- **Mis à jour** : 2026-09-15T12:58Z
- **Source** : https://www.mql5.com/en/code/51095
- **Fichiers** : `Auxiliary_closing_tool.mq5`

> This is an auxiliary take profit and stop loss tool, which can help you to tight stop loss and dynamic take profit. Updated

## Description

Two parameters;

The first one sets the stop loss amount, which must be negative. It does not work without input.

The second one is the take profit multiplier, based on the stop loss value.

The tool has a disadvantage, it does not recognise pending orders.

It has the advantage that a set stop loss will default to an order that does not require the tool to operate, making it convenient for users to hold both long-term and short-term orders.

It has two ways of stop loss: one is to set a stop loss for one of the orders to guide the closing of the position.

The second is to close the position using a multiple of the input.

This tool is designed to strictly limit the stop loss, especially for people who often trade stop loss frequently. If you often arbitrarily stop loss, then you can use it to discipline yourself.
