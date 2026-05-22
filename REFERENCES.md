# References

Canonical citations for all 20 modules in this playground.

---

## Foundational Monad Papers

**Moggi 1991**
> Moggi, E. (1991). Notions of Computation and Monads. *Information and Computation*, 93(1), 55–92.
> https://www.cs.cmu.edu/~crary/819-f09/Moggi91.pdf
> The original categorical treatment of monads as models of computation.

**Wadler 1992**
> Wadler, P. (1992). Monads for Functional Programming. In *Advanced Functional Programming*, LNCS 925, 24–52.
> https://homepages.inf.ed.ac.uk/wadler/papers/marktoberdorf/baastad.pdf
> The paper that brought monads to functional programmers. Covers Maybe, List, State, IO.

**Wadler 1994**
> Wadler, P. (1994). Monads and Composable Continuations. *Lisp and Symbolic Computation*, 7(1), 39–55.
> https://homepages.inf.ed.ac.uk/wadler/papers/cont-monad/cont-monad.ps
> Introduces the Cont monad and continuation-passing style.

**Jones 1995**
> Jones, M.P. (1995). Functional Programming with Overloading and Higher-Order Polymorphism.
> In *Advanced Functional Programming*, LNCS 925, 97–136.
> https://web.cecs.pdx.edu/~mpj/pubs/springschool95.pdf
> The Reader monad, type classes, and transformer patterns.

**Launchbury & Peyton Jones 1994**
> Launchbury, J. & Peyton Jones, S. (1994). Lazy Functional State Threads.
> *PLDI '94*, 24–35.
> https://www.microsoft.com/en-us/research/wp-content/uploads/1994/06/lazy-functional-state-threads.pdf
> Introduces the ST monad and the `runST` encapsulation.

**Swierstra 2008**
> Swierstra, W. (2008). Data Types à la Carte. *Journal of Functional Programming*, 18(4), 423–436.
> https://www.cs.ru.nl/~wouters/Publications/DataTypesALaCarte.pdf
> Foundational paper on the Free monad approach to extensible DSLs.

---

## Foundational Comonad Papers

**Uustalu & Vene 2005**
> Uustalu, T. & Vene, V. (2005). The Essence of Dataflow Programming.
> In *APLAS 2005*, LNCS 3780, 2–18.
> https://cs.ioc.ee/~tarmo/papers/aplas05.pdf
> Introduces comonadic dataflow; Env, Traced, Stream comonads.

**Uustalu & Vene 2008**
> Uustalu, T. & Vene, V. (2008). Comonadic Notions of Computation.
> *Electronic Notes in Theoretical Computer Science*, 203(5), 263–284.
> https://cs.ioc.ee/~tarmo/papers/icalp08.pdf
> Systematic treatment of comonads as notions of context-dependent computation.

**McBride 2001**
> McBride, C. (2001). The Derivative of a Regular Type is its Type of One-Hole Contexts.
> Unpublished manuscript.
> https://strictlypositive.org/diff.pdf
> Proves zippers arise as derivatives; every zipper is a comonad.

**Kmett comonad package**
> Kmett, E. (2008–present). comonad: Comonads.
> https://hackage.haskell.org/package/comonad
> https://github.com/ekmett/comonad
> The canonical Haskell comonad library. Includes Store, Env, Traced, transformers.

**Overton 2014**
> Overton, D. (2014). Comonads in Haskell. Speaker Deck presentation.
> https://speakerdeck.com/dmoverton/comonads-in-haskell
> Accessible slides covering Store, Env, Traced, and cellular automata.

**Milewski 2017**
> Milewski, B. (2017). Comonads. Category Theory for Programmers blog.
> https://bartoszmilewski.com/2017/01/02/comonads/
> Categorical treatment with Haskell code: Cofree, Store, and product comonads.

---

## Monad/Comonad and Category Theory

**Wadler 1992b**
> Wadler, P. (1992). The Essence of Functional Programming.
> *POPL '92*, 1–14.
> https://homepages.inf.ed.ac.uk/wadler/papers/essence/essence.ps
> Monads as a structuring tool; algebraic effects.

**Liang, Hudak & Jones 1995**
> Liang, S., Hudak, P. & Jones, M. (1995). Monad Transformers and Modular Interpreters.
> *POPL '95*, 333–343.
> https://web.cecs.pdx.edu/~mpj/pubs/modinterp.pdf
> Systematic monad transformer stacking (StateT, ReaderT, WriterT).

**Milewski 2014**
> Milewski, B. (2014–2019). Category Theory for Programmers.
> https://bartoszmilewski.com/2014/10/28/category-theory-for-programmers/
> Free monads, adjunctions, Kan extensions, comonads.

---

## Connections: Operads, Dendroidal Types, Topoi

**Berger, Moerdijk 2007**
> Berger, C. & Moerdijk, I. (2007). Resolution of Coloured Operads and Rectification of Homotopy Algebras.
> https://arxiv.org/abs/math/0512576
> Dendroidal sets as a model for ∞-operads; Cofree [] ≅ free operad on a set.

**Cisinski & Moerdijk 2011**
> Cisinski, D.-C. & Moerdijk, I. (2011). Dendroidal Sets as Models for Homotopy Operads.
> https://arxiv.org/abs/0902.1954
> The dendroidal category Ω: objects are rooted trees, morphisms are operad maps.

**Jacobs 1999**
> Jacobs, B. (1999). Categorical Logic and Type Theory. Elsevier.
> Institutions, fibred categories, and comonadic semantics.

**Spivak 2013**
> Spivak, D.I. (2013). The Operad of Wiring Diagrams.
> https://arxiv.org/abs/1305.0297
> Operads as wiring diagrams; connection to comonadic dataflow networks.

---

## HaskellWiki and Online Resources

- All About Monads: https://wiki.haskell.org/All_About_Monads
- Haskell/Understanding monads: https://en.wikibooks.org/wiki/Haskell/Understanding_monads
- Control.Monad.Free: https://hackage.haskell.org/package/free
- Control.Comonad: https://hackage.haskell.org/package/comonad
- Comonadic builders (Shersh): https://chshersh.com/blog/2019-03-25-comonadic-builders.html
- The Comonad.Reader (Kmett blog): http://comonad.com/reader/
