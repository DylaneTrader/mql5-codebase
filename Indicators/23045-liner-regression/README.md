# Liner regression

- **Catégorie** : Indicators
- **Auteur** : [Mladen Rakic](https://www.mql5.com/en/users/mladen)
- **Publié** : 2018-11-02T20:14Z
- **Mis à jour** : 2026-09-15T12:57Z
- **Source** : https://www.mql5.com/en/code/23045
- **Fichiers** : `Linear_regression.mq5`

> Linear regression

## Description

**Theory:**

Linear regression attempts to model the relationship between two variables by fitting a linear equation to observed data. One variable is considered to be an explanatory variable, and the other is considered to be a dependent variable. For example, a modeler might want to relate the weights of individuals to their heights using a linear regression model. The equation is the following:

![](https://c.mql5.com/18/290/F-1__1.gif)

Where x is a number of bars and y are prices.

The ratios of the mentioned equation are calculated as follows:

![](https://c.mql5.com/18/290/F-2__1.gif)

![](https://c.mql5.com/18/290/F-3__1.gif)

There are quite a few good implementations (some are explained in a very good way here : [3 Methods of Indicators Acceleration by the Example of the Linear Regression](/en/articles/270) but there are some issues that needed to be addressed (mainly that some methods are not suitable for usage on in-code data ...).

**This version:**

This is "yet another" method that is producing exact results (without an approximation) as the "to the last letter" method, that can be used on arbitrary data and is fast (it is faster than even the method that is using built in functions to speed up the calculation). Execution time does not depend on the calculation period (it is negligible slower for very large periods than the calculation for short periods) which makes it suitable for usage in all sorts of filtering / calculating / smoothing ...

**Usage:**

You can use the color change as a signal

![](https://c.mql5.com/18/290/cb__74.png)
