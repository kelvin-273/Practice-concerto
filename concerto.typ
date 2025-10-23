#let mycolours = (
  black: rgb("040820"),
  rose: rgb("A53860"),
  coral: rgb("F49390"),
  green: rgb("2EC4B6"),
  white: rgb("FFFFFF")
)
#let title(it) = {
  set text(mycolours.green, size: 24pt)
  set align(center)
  heading(it)
}
#let mystyle(content, dark: false) = {
  set page(fill: mycolours.black) if dark
  set page(numbering: "- 1 -")
  set text(font: "Avenir", size: 12pt)
  set text(mycolours.white) if dark
  set text(mycolours.black) if not dark
  
  show heading.where(level: 1): it => {
    set text(mycolours.green, size: 24pt)
    set align(center)
    it
  }

  show heading.where(level: 2): it => {
    set text(mycolours.coral)
    set align(center)
    it
  }

  show heading.where(level: 3): it => {
    set text(mycolours.coral)
    //set align(center)
    it
  }

  set box(fill: mycolours.green)
  set box(inset: 10pt, radius: 10pt, width: 100%)
  set box(fill: mycolours.green.transparentize(60%))
  show box: it => {
    set align(center)
    set par(justify: true)
    it
  }
  content
}
#show: mystyle

#set par(justify: true)
#let todo(content) = text(mycolours.rose.lighten(10%), [(TODO: #content)])
#let todo(content) = text(mycolours.green.lighten(10%), [(TODO: #content)])
#let note(content) = text(mycolours.green.lighten(10%), [(NOTE: #content)])

#let evn = $x$
#let sle = $y$
#let psn = $phi$
#let Evn = $arrow(evn)$
#let Sle = $arrow(sle)$
#let Psn = $arrow(psn)$

//= Katya's Concerto
#title[Primer on Probabilistic Modelling for Event-Based Demand Forecasting]

== 1. Background

Compass group, a company that supplies the food and drinks for many of the big events in Melbourne, are looking to improve their sales forecasting capabilities. 
Over three years, they have collected data on the concerts they've catered for.
This data includes event-specific information, observed demographics, and sales data for each of the items they supply.
Their current forecasting consists of filtering the data for the genre and subgenre, and computing the predicted sale amount for each item as the average amount sold for that item across each of the previous events.
We think we can do better than that.
Here, we formalise and construct a probabilistic models to predict sales for any given event
and as we will show, such an approach can also be used to provide uncertainty estimates, allowing for robust planning in worst-case scenarios.

== 2. Available Data
The data provided by compass contains somewhere between 100 to 1,000 data points with the following features:
- *Event-specific features*: Artist name, Genre, Subgenre, Day of week, Year, ...
- *Observed demographics*: Classified age range, Aggregate gender, Number of audience members, ...
- *Sales of each item*: Hot food, Water, Beer, Wine, Spirits, Cider, MDMA, ...

For now, we want to be able to use this data to predict total sales, and in the future, we may use this to plan how much of each item to order (SKU).

== 3. Current Approach -- Merits and Limitations
The currently used approach for estimating total sales for a given event is to filter the data for previous events in the same genre and subgenre, and then compute the average sales across the filtered events. This is a reasonable starting point for estimating future sales. Here, we formalise this approach and discuss its merits and limitations.

For a given event $i$, let $x_i$ be an encoding of the event-specific features, and $y_i$ be the total sales.
The dataset over all recorded events is written $X = ((x_1, y_1), dots, (x_n, y_n))$.
Let $hat(y)(x)$ be the estimated sales for an unobserved event with event-specific attributes $x$.
The method first filters a subset $X'$ of the data whose event-specific attributes match that of $x$, and then computes the average sales over the events in $X'$, i.e.

$ 
X' = "filter-by-subgenre"(X, x),
&
#h(1em)
&
hat(y)(x) = 1/(|X'|) sum_((x_i, y_i) in X') y_i.
$
Note that $|X'|$ denotes the number of data-points in $X'$

*Merits*:\
#text(mycolours.rose)[If we had infinite data] this method would:
- give the true expected sales (i.e. the average total sales over for the same event sampled over infinite universes), i.e.
  $hat(y)(x) = EE[y|x]$.
- on average, minimise the squared difference between the estimated sales and the sales we actually observe, i.e.
  $hat(y)(x) = arg_y' min EE_y [(y - y')^2]$

In other words, if we had access to trillions and trillions of event records, and were to host another 1,000 events, our estimate the total sales across the 1,000 events would be super close to the true total sales.

*Limitations*:
- The data that we have is fairly limited and further limited after filtering, meaning that each prediction is only dependent on a small subset of data and highly influenced by noise in the data. (#text(mycolours.rose)[Particularly weak in niche subgenres])
- The method may be misspecified for the business' actual needs.
  - If the business can retain stock then they may loose out on potential sales by under estimating a worst-case scenario.
//- The method makes the implicit assumption that current sales are independent of time.
  //- The business may choose to ignore this given that concert attendance and behaviours may have changed since the lock-downs and more time may be required to observe steady-state behaviour.
- The method has no way to provide estimates for unseen categories.
- The method has no way to incorporate uncertainty into its estimates.
- The method discards information about related subgenres in its estimation.

== 4. Introduction to Probabilistic Thinking

Imagine planning drinks for a concert. You might ask: "How much beer should we bring?" A deterministic model might say: "Bring exactly 800 units." But in the real world, demand varies—maybe due to weather, artist popularity, or the energy of the crowd. A *probabilistic model* accounts for this uncertainty and tells us things like:

> "There's a 70% chance demand will be between 700 and 900 beers."

This section introduces key ideas that let us model this kind of uncertainty formally.

=== 4.1 Probabilistic Models: $Pr(y | x, theta)$

At the core of probabilistic thinking is the idea of modelling _distributions_, not just point values.
We write:
$
Pr(y | x, theta)
$

This means:
- $y$: The thing we're trying to predict (e.g. total sales or number of beers sold),
- $x$: The known features (e.g. genre, day of week, audience age),
- $theta$: Parameters of the model (e.g. *how much* genre affects sales),
- $Pr(dot)$: The probability or uncertainty around the outcome.

In this formulation, all of the information about the event is encoded in $x$, and $theta$ encodes information about how to combine the event-specific information into $y$.

Instead of predicting _a single number_, we use the model to get a *distribution over possible outcomes*.

=== 4.2 Priors, Likelihoods, and Posteriors

Now that we have this distribution $Pr(y | x, theta)$ we can compute

Probabilistic models learn by combining:
- *Prior*: What we believe about parameters $theta$ before seeing the data (e.g., beer is usually more popular than cider).
- *Likelihood*: How likely the observed data is under a given parameter choice.
- *Posterior*: What we believe about parameters after seeing the data.

This is summarised by Bayes' Rule:

$
Pr(theta | text("data")) = (Pr(text("data") | theta) dot Pr(theta)) / Pr("data")
$

In practice: the more data we have, the more our beliefs (posterior) are shaped by the actual outcomes, rather than our prior assumptions.

=== 4.3 Why Probabilistic Thinking Helps

- We can _quantify risk_ (e.g. stockouts or waste).
- We get _confidence intervals_, not just guesses.
- We can _simulate outcomes_ to test decisions under uncertainty.
- Rostering

In short: probabilistic models let us plan _flexibly_, not _fragilely_.

== 5. Making Predictions

Once we have a probabilistic model, we still need to make decisions. For example, how many hot dogs should we bring? We can extract *point predictions* or *ranges* from the model depending on business needs.

=== 5.1 Point Estimates

Common summary statistics include:
- *Expected value (mean)*: Best average guess over repeated samples.
- *Mode*: The most likely single outcome.
- *Median*: 50% chance demand is above or below this point.

These are useful when you need a _single number_, like how much to stock by default.

=== 5.2 Maximum Likelihood vs Bayesian Estimation

There are two ways to fit probabilistic models:

- *Maximum Likelihood Estimation (MLE)*: Find the best-fit parameters $hat(theta)$ that make the observed data most likely. This is often used in Excel's regression tools.
- *Bayesian Estimation*: Keep uncertainty about parameters and integrate it into predictions. This gives richer output (e.g. confidence bounds), but usually needs simulation or external tools (like Python or R).

In Excel, most methods you'll use are implicitly MLE-based, though you can approximate Bayesian ideas by bootstrapping or simulating variation.

=== 5.3 Predictive Intervals and Risk

Instead of asking “what’s the most likely outcome?”, we can ask:
- What’s the *range* of plausible outcomes?
- What’s the chance we run out of stock?
- What’s the chance we massively overstock?

To answer these, we can simulate many scenarios from the probabilistic model and look at percentiles (e.g. 10th to 90th percentile).

=== 5.4 Robust Planning

Sometimes the safest choice isn't the average -- it’s the plan that performs *well across a range of outcomes*. For example:
- Stock enough beer to meet demand 90% of the time, even if we overstock a little.
- Prioritise low-cost items for overstock (e.g. water), and minimise risk for expensive ones (e.g. spirits).

This is called *robust optimisation* -- planning with uncertainty in mind.

== 6. Modelling Options

Now let's build some models. We will start with models that are simple and gradually build up to models that are more complex.

#{
box[
  *\~ Note about Exponential families \~*

  While we have mentioned that many Bayesian approaches are considered more difficult or intractable in Excel, an exception is made for a family of distributions known as the *Exponential Family*.
  A distribution from the exponential family is a distribution whose likelihood can be expressed as
  $
  Pr(x | theta) = h(x) exp[eta(theta) dot T(x) - A(theta)]
  $
  This covers a broad range of probability distributions, such as the Bernoulli, Binomial, Poisson, Exponential, Gamma, Beta, Direchlet, and Normal distributions.
  Any distribution in such a form is guaranteed to have a what's known as conjugate prior, i.e. a distribution $Pr(theta)$ that can be updated via a deterministic sequence of elementary operations given the data.
  This is ideal for use in Excel and as such, where we can, we will try to focus on models that can be shown to be part of the exponential family.

  Reference: #link("https://en.wikipedia.org/wiki/Exponential_family")
]}

=== 6.1 Linear Demand Model (Global)
The first model we will look at is the linear model.
In a linear model, a target variable $y$ is a linear combination of its features, often expressed as $y = beta^top x = sum_i beta_i x_i$ (or $arrow(y) = A arrow(x)$ in vector form).
Sometimes this linear models are expressed as $y = beta^top x + beta_0$ where $beta_0$ is a biasing term but this can still be expressed in the previous form as $y = beta'^top x'$ where $beta' = (beta_0, beta_1, dots, beta_n)$ and $x' = (1, x_1, dots, x_n)$.
However, such an expression doesn't account for variation in $y$ given fixed $x$; two showings of the same concert will most likely have different recorded sales, even if hosted on the same day, just due to the randomness of individual choice.
To account for this, probabilistic versions of the linear model include a random variable $epsilon$ sampled from some distribution to capture the residual variance in $y$.
Assuming $epsilon$ is sampled from a normal distribution with mean $mu = 0$ and variance $sigma^2$, the probabilistic version of this model is expressed as
$
y = beta^top x + epsilon, #h(1em) epsilon ~ cal(N)(0,sigma^2)
$
and its likelihood is
$
Pr(y | x, theta = (beta, sigma)) = 1 / sqrt(2pi sigma^2) exp(-(y - beta^top x)^2/sigma^2).
$

This model has the following properties:
- $EE[y|x] = beta^top x$
- $"Var"(y|x) = sigma^2$

=== Maximum Likelihood Estimate


==== TODO:
- Maximum Likelihood estimate
- Bayesian Posterior inference
  - Conjugate Priors
  - Mode and Mean estimates of parameters

=== 6.2 Scaled Linear Model
For any given concert, the size of our under- or over-estimation is often *proportional to the number of attendees*, not fixed.
The number of beers bought by 100 attendees may vary by \~40 whereas the number bought by 1,000 attendees may vary by \~400.
In the next model, demand is considered to be the product of the number $n_p$ of attendees multiplied by the preference of each attendee in expectation given by
$
y = n_p dot (beta^top x + epsilon) #h(1em) epsilon ~ cal(N)(0,sigma^2).
$
with a likelihood of
$
Pr(y | x, theta = (beta, sigma)) = 1 / sqrt(2pi n_p^2 sigma^2) exp(-(y - n_p dot beta^top x)^2/(n_p^2 sigma^2)).
$
Fortunately, this is still within the exponential family, so many of the properties of exponential families still apply.

This model has the following properties:
- $EE[y|x] = n_p dot beta^top x$
- $"Var"(y|x) = n_p^2 dot sigma^2$


=== 6.3 Summed Mixture Models
- Assumes that sales are the sum of sales from distinct groups of attendees
- To be continued...

== 7. Recommendations
- Suggested model(s) for implementation
- Suggested model(s) for future exploration
- Next steps (e.g. improving data quality, collecting new features)


/*
A probabilistic model is a model of the form $Pr(y | x)$ that computes the *probability* of *observing* a random event $y$ *given* some other event $x$.
This could be the probability of observing rain or shine for a given temperature 
or the probability of observing $sle$ heads from 10 coin flips given that the coin is bent with angle $evn$.
#footnote[Sometimes you're just on a bus with some time to kill, a coin, a wrench, and a hammer #emoji.face.smirk]
//or #todo("third example").
However, probabilistic models aren't necessarily limited to single variables and parameters.
//#todo("Example of a multi-variable model.")
In our case, we wish to compute $Pr(arrow(y) | arrow(x))$ where $arrow(y)$ is a vector of all sales for a given event and $arrow(x)$ is a vector representing the event-specific attributes.
Furthermore, certain models have parameters

Using a probabilistic model for sales given event, we can estimate several summary statistics about this distribution that can be useful in the planning of events, such as estimated demand or worst-case demand.

#todo("Incorporating data")

== Linear Probabilistic Model
The first model we will consider is the linear probabilistic model.
In a linear probabilistic model, the target variable $y$ is a linear combination of the inputs $x$ with some randomly sampled error. Typically, the error is assumed to be normally distributed, giving the following model, i.e. $ y = beta^top x + epsilon, #h(1em) epsilon ~ cal(N)(0, sigma) $
which has a likelihood of $
Pr(y | x, theta = (beta, sigma)) = 1 / sqrt(2pi sigma^2) dot exp((y - beta^top x)^2 / 2 sigma)
$

#todo("Visualisation of mean line with heat-map standard standard deviation; whilte background, navy blue heat, cerise data points.")

== Linear model 2: a distribution of sales and their volume

A next extension to the proposed linear model is to assume that the there are features defined by $beta$ that contribute to the distribution of how likely each item is to be ordered for a given concert and

== Gaussian Mixture Model for sampling attendees

The Linear model previously considered assumes that the sales are a direct result of the attributes of the concert as opposed to the sum of individual sales of the attendees sourced by the concert. The next model we consider works by simulating this generative process of sales via the sampling of individuals with their own preferences.

Let $x$ be the vector denoting the concert-specific attributes.
The concert gets advertised and as a result, samples a set of attendees with their own preferences for food and drink. 

== Model #emoji.arrow.r ??? #emoji.arrow.r Profit
At some point, the business needs to place orders for exact quantities of each item to stock the event. While the probabilistic model provides an accurate description of the sampling process of total sales, it wouldn't make sense for the business to then order 10,000 ciders with probability 0.8 or 7,000 ciders with probability 0.2.
#footnote[I mean, they could. It'd basically be the "Surprise me!" of wholesale orders.]
They get one choice.
Hence, we need a way to estimate the amount of each item to order that is suitable to the business requirements.

#todo("Common ways")

#todo("Expected value")

== Comparison to the current estimator

#todo("Merits and limitations of the derived approach")

= Appendix

Who's appendix?

= Old stuff

An even with event-specific attributes $arrow(x)$ will draw a crowd from a distribution of people. Each person in the crowd has certain characteristics represented with vector $Psn$ that determines their age, gender, and anything else that we may deem interesting.

The distribution of these characteristics is given by $Pr(Psn | Evn)$.
Each person in the crowd will go and order some amount of snacks and drinks. However, the probability of items ordered and the amount of each item may vary with respect to both the person-specific attributes $Psn$ and the event-specific attributes $Evn$.
Your average 35-year old may be less inclined to pack away a full keg of beer at a chamber soiree than they would a punk show while the fresh out of high school 18 year old may not be as aware of the social customs surrounding each of the events.
As such, The sales of each of the items per individual also depend on the event-specific attributes and thus have probability $Pr(Sle | Psn, Evn)$.
Putting these together, $Pr(Sle | Evn)$ is the marginal probability
$
Pr(Sle | Evn)
  &= integral Pr(Sle, Psn | Evn) dif Psn \
  &= integral Pr(Sle | Psn, Evn) dot Pr(Psn | Evn) dif Psn
$

*/
