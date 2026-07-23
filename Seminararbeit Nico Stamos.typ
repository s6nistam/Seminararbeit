#import "/utils.typ": *
#set text(lang: "de")

#show: show-theorion

#let abstract = [
    = Abstract
    Diese Seminararbeit beschäftigt sich mit dem Optimizing a Discrete Loss (ODIL) Framework. ODIL ist ein neues Framework welches partielle Differentialgleichungen (PDGs) durch Optimierung einer Loss-Funktion löst. Aufgrund der Neuheit dieses Frameworks bestehen noch ungeklärte Fragen. Diese Arbeit widmet sich einigen von diesen. Spezifisch wird ODIL in Bezug auf die CFL-Bedingung untersucht und mit der Finite Differenzen Methode verglichen. Um dies zu erreichen wurde ODIL auf die 1D-Wellengleichung und die 1D-Burgers-Gleichung mit verschiedenen Gittergrößen und Parametern angewandt, und im Fall der 1D-Wellengleichung mit der Finite Differenzen Methode verglichen.\
    Als Ergebnis zeigte sich, dass bei Nutzung des L-BFGS-B Verfahrens als Optimierer die CFL-Bedingung außer Acht gelassen werden kann, allerdings für den Preis höheren Rechenaufwandes. Wird das Gauß-Newton-Verfahren als Optimierer gewählt, muss weiterhin die CFL-Bedingung erfüllt werden, um gute Ergebnisse zu erzielen.\
    Somit ist es möglich, die CFL-Bedingung durch ODIL außer Kraft zu setzen, aber ob es sich Alternativen gegenüber hinsichtlich des Rechenaufwands lohnt ist fragwürdig und könnte separat in einer Folgearbeit untersucht werden.
]
#show: seminar-paper.project.with(
    title: [Einführung in ODIL],
    subtitle: [Analyse und Vergleich optimierungsbasierter und klassischer numerischer Verfahren zur Lösung partieller Differentialgleichungen],

    university: [Fachhochschule Aachen],
    faculty: [Fachbereich 9 - Medizintechnik und Technomathematik],
    institute: [Angewandte Mathematik und Informatik],
    seminar: [Seminararbeit],

    first-supervisor: "Erstbetreuer",
    first-supervisor-name: "Prof. Dr. rer. nat. Matthias Grajewski",
    first-supervisor-institure: "FH Aachen - Fachbereich 9 - Medizintechnik und Technomathematik",


    second-supervisor: "Zweitbetreuer",
    second-supervisor-name: "Dr. Benedict Geihe",
    second-supervisor-institure: "Universität zu Köln - Institut Mathematik - Numerische Simulation",

    submit-by: [Eingereicht durch],

    semester: german-dates.semester(datetime.today()),

    author: "Nico Stamos",
    email: "nico.stamos@alumni.fh-aachen.de",
    show-declaration-of-independent-work: false,
    include_paths: ("../EidesstattlicheErklärung_Seminararbeit_AMI_Nico_Stamos.pdf",),
    abstract: abstract
)

// #show: slides.with(
//     title: [Einführung in ODIL],
//     subtitle: [Analyse und Vergleich optimierungsbasierter und klassischer numerischer Verfahren zur Lösung partieller Differentialgleichungen],

//     author: "Nico Stamos",
//     email: "nico.stamos@alumni.fh-aachen.de",
// )

= Einleitung

Diese Seminararbeit beschäftigt sich mit dem Optimizing a Discrete Loss (ODIL) @karnakov_optimizing_2023 Framework, welches einen innovativen, optimierungsbasierten Ansatz zur numerischen Lösung partieller Differentialgleichungen (PDGs) verfolgt. PDGs können genutzt werden, um physikalische Prozesse zu modellieren. Der klassische Ansatz diese zu lösen ist jedoch nicht immer geeignet. Klassische Verfahren wie Finite Differenzen oder Finite Elemente liefern schnelle und unter den richtigen Bedingungen verlässliche Diskretisierungen, können aber mit schlecht gestellten Problemen oder komplexen Rand-/Anfangsbedingungen (z.B. nur manche Werte im Inneren gegeben anstatt Anfangs- und/oder Randwerte) nicht arbeiten. ODIL verspricht hier einen alternativen Weg, indem die Diskretisierung einer PDG in eine Loss‑Funktion überführt wird und diese Loss‑Funktion anschließend mit Optimierungsverfahren minimiert wird.
\
ODIL beruht auf dem Prinzip „diskretisieren‑dann‑differenzieren“: Aus einer diskreten Approximation der PDG wird eine differenzierbare Loss‑Funktion konstruiert, deren Nullstelle die diskretisierte PDG erfüllt. Durch Automatic Differentiation (AD) lässt sich der Gradient der Loss-Funktion effizient berechnen. In Kombination mit Optimierungsverfahren wie Gauß-Newton oder L‑BFGS‑B ergibt sich ein numerisches Verfahren, das sich in vielen Fällen anders verhält als direkte Zeit‑/Raumintegrationsverfahren, z.B. bezüglich Konvergenzgeschwindigkeit, Robustheit gegenüber Startlösungen und der Rolle klassischer Stabilitätsbedingungen wie der Courant-Friedrichs-Lewy-Bedingung (CFL).
\
Ziel dieser Arbeit ist eine Analyse von ODIL im Vergleich zur Finite‑Differenzen‑Methode. Dazu werden sowohl lineare als auch nichtlineare PDGs anhand von ausgewählten Beispielen untersucht. Schwerpunkte sind: (i) das Verhalten verschiedener Optimierer innerhalb des ODIL‑Frameworks, (ii) der Einfluss der CFL‑Zahl und ob ODIL klassische Stabilitätsanforderungen abschwächt oder verändert, (iii) die Effekte von Multiresolution‑Strategien (mODIL) sowie (iv) die praktische Einsetzbarkeit von ODIL bei nichtlinearen Problemen.
\
Die Arbeit ist wie folgt gegliedert: Zunächst werden die theoretischen Grundlagen zu Newton‑ und Quasi‑Newton‑Verfahren, zu Finite Differenzen und zur CFL‑Bedingung dargelegt. Anschließend wird ODIL formal eingeführt, inklusive multiresolution ODIL und der Konstruktion geeigneter Loss‑Funktionen. Im experimentellen Teil folgen Vergleiche anhand der 1D‑Wellengleichung und Untersuchungen an der 1D-Burgers‑Gleichung. Dort werden Implementierungsdetails, Experiment-Aufbauten und Resultate präsentiert. Abschließend werden die Befunde zusammengefasst und Limitationen sowie mögliche weiterführende Arbeiten diskutiert.

// #lorem(380)
// #theorem[satz] <satz>
// #lemma[lemma]
// #theorion-restate(filter: <satz>)
// #definition[Definition]
// #anmerkung[a]

#pagebreak()
= Theoretische Grundlagen

== Newton-Verfahren und Quasi-Newton-Verfahren

=== Standard-Newton-Verfahren
Das Newton-Verfahren ist ein iteratives Verfahren zum Finden approximativer Lösungen nichtlinearer Gleichungssysteme der Form $f(x) = 0,f: RR^n -> RR^n$, wobei $f$ differenzierbar sein muss.\
Die Iterationsvorschrift $x_(i + 1) = Phi(x_i)$ des Newton-Verfahrens ist definiert als 
#definition(title: "Newton Iteration")[$ Phi(x) = x - (D f(x))^(-1) f(x) $ wobei $D f$ die Jacobi-Matrix von $f$ darstellt.]
#theorem(title: "Newton-Verfahren")[ Fixpunkte der Newton Iteration lösen das Problem $ f(x) = 0. $]
Das Newton-Verfahren kann unter bestimmten Voraussetzungen auch dazu verwendet werden, Optimierungsprobleme zu lösen.

#korollar(title: "Newton Verfahren für Optimierungsprobleme")[Gegeben sei $ f: RR^n -> RR, f "2 mal differenzierbar" $ $ Phi(x) = x - (D^2 f(x))^(-1) D f(x) $ dann gilt:
$ Phi(x^*) = x^* <=> D f(x^*) = 0 $]
Ohne weitere Aussagen, z.B. über strikte Konvexität der Funktion $f$, ist keine Aussage darüber möglich, ob es sich bei $x^*$ um eine Extremstelle oder z.B. einen Sattelpunkt handelt.
Die Theorie dieses Abschnittes basiert auf #cite(<plato_iterative_2021>, form:"prose", style:"thieme")\

=== Gauß-Newton-Verfahren
Das Newton-Verfahren kann ebenfalls benutzt werden, um nichtlineare Kleinste-Quadrate-Probleme zu lösen. Die folgende Vorstellung basiert auf den Informationen aus @grippo_methods_2023. Gegeben sei eine Funktion $r: RR^n -> RR^m$, welche in jeder Komponente 2 mal stetig differenzierbar ist. Das Kleinste-Quadrate-Problem für $r(x) = 0$ zu lösen ist äquivalent dazu, die Funktion $f(x) = 1/2 sum_(i = 1)^m r_i^2(x)$ zu minimieren.
Die Idee des Gauß-Newton-Verfahrens ist es nun, $r$ in jeder Iteration durch eine lineare Taylor-Approximation zu ersetzen. Also $ f(x) &approx 1/2 sum_(i = 1)^m (r(x_k) + D r(x_k) (x - x_k))_i^2\
&= 1/2 norm(underbrace(r(x_k),b) + underbrace(D r(x_k), -A) underbrace((x - x_k), tilde(x)))^2, $
wobei $D r$ die Jacobi-Matrix von $r$ ist und $norm(.)$ die $L^2$-Norm. \
$limits(min)_(x in RR^n) f(x)$ kann nun als lineares Ausgleichsproblem interpretiert werden, welches, wenn $D r$ vollen Rang hat, folgende exakte Lösung hat:
$ tilde(x)  &= (A^T A)^(-1)A^T b\
(x - x_k) &= - (D r(x_k)^T D r(x_k))^(-1) D r(x_k) r(x_k)\
x &= x_k - (D r(x_k)^T D r(x_k))^(-1) D r(x_k) r(x_k) $
Dieses $x$ wird als $x_(k + 1)$ gewählt. Somit lautet die Iterationsvorschrift des Gauß-Newton-Verfahrens wie folgt:
#definition(title:[Gauß-Newton-Verfahren])[$ Phi^("GN")(x_k) = x_k - (D r(x_k)^T D r(x_k))^(-1) D r(x_k) r(x_k) $]<def_gauß_newton>
Dieses Verfahren ist äquivalent zu einem Newton-Verfahren auf $f$, in welchem der quadratische Term der Taylor-Approximation von $f$ fallen gelassen wurde. Somit teilt es sich die lokale Konvergenz des Newton-Verfahrens und in vielen Fällen einen großen Teil seiner Geschwindigkeit.

=== BFGS-Verfahren
#anmerkung[Im Folgenden wird Optimierung mit dem Finden eines Minimums gleichgesetzt.\ Dies wird durch folgende Gleichung begründet: $ max_(x in X) f(x) = min_(x in X) - f(x) $]
Das Newton-Verfahren wird in der Praxis oft genutzt @plato_iterative_2021 @ulbrich_unrestringierte_2012. Es hat allerdings einige Nachteile, die verbessert werden können:
- Das Newton-Verfahren löst in jeder Iteration ein Lineares Gleichungssystem exakt, obwohl es in den meisten Fällen nie die exakte Lösung erreicht und was gar nicht möglich ist, wenn die Jacobi- bzw. Hesse-Matrix an der Stelle nicht invertierbar ist.
- Das Newton-Verfahren konvergiert nur lokal. Eine ungeeignete Wahl des Startpunktes führt zu unbrauchbaren Ergebnissen.
- Das Newton-Verfahren braucht eine Ableitung (oder im Fall von Optimierung sogar zwei), welche eventuell nicht existieren oder sehr teure Operationen zum ausrechnen, auswerten und invertieren mit sich bringen.\
Um einzelne oder mehrere dieser Probleme zu behandeln existieren sogenannte Quasi-Newton-Verfahren. Eines davon ist das BFGS Verfahren.\
Im Gegensatz zum Newton-Verfahren ist das BFGS-Verfahren von Anfang an nur für Optimierung gemacht.
Unser Startpunkt beim Newton-Verfahren sieht also wie folgt aus:
$ Phi(x) = x - (D^2 f(x))^(-1) D f(x) $
Die Idee ist es nun, die eventuell nicht existente, oder teuer zu berechnende $D^2 f(x)$ in jedem Schritt durch ein $H_k$ zu ersetzen. Die relevanten Eigenschaften von $D^2 f(x)$ sind, dass sie in einer Umgebung um strikt lokale Minima spd ist, und dass sie die Taylor-Approximation ersten Grades erfüllt:
$ D f(x_(k+1)) approx D f(x_k) + D^2 f(x_k) (x_(k+1) - x_k) $
#definition(title:[Spd Eigenschaft])[Eine Matrix $A in RR^(n times n)$ heißt symmetrisch positiv definit (kurz spd), wenn gilt:
- $A^T = A$
- $x^T A x > 0 forall x in RR^n$]
Dies motiviert dazu, die Anforderungen an $H_k$ wie folgt zu setzen:
- $H_k$ spd
- $ D f(x_(k+1)) = D f(x_k) + H_k (x_k) (x_(k+1) - x_k) $
Da $H_k$ in jedem Schritt invertiert werden muss, wird zusätzlich folgendes gefordert:
- $ H_(k + 1) = H_k + gamma_k_1 u_(1,k)u_(1,k)^T + gamma_k_2 u_(2,k)u_(2,k)^T $
Dies hilft durch die Sherman-Morrison-Woodbury-Formel bei der Berechnung der Inversen.
#definition(title: [Sherman-Morrison-Woodbury-Formel])[Es sei $A in RR^(n times n)$ invertierbar, $u, v in RR^n$ mit $1 + v^T A^(-1) u != 0$, dann gilt: $ (A + u v^T)^(-1) = A^(-1) - (A^(-1) u v^T A^(-1))/(1 + v^T A^(-1) u) $]
Aufgrund von Punkt 3 wird das BFGS-Verfahren ein symmetrisches Rang-2-Verfahren genannt.
Letztlich führt uns dies zur folgenden Formel zur Berechnung von $H_k$ und $H_k^(-1)$:
#definition(title: "BFGS-Formel")[$ H_(k+1) = H_k + (y_k y_k^T)/(y^T d_k) - (H_k d_k (H_k d_k)^T)/(d_k^T H_k d_k) $
$ H_(k+1)^(-1) = H_k^(-1) + ((d_k - H_k^(-1) y_k)d_k^T + d_k (d_k - H_k^(-1) y_k)^T)/(d_k^T y_k) - ((d_k - H_k^(-1) y_k)^T y_k)/((d_k^T y_k)^2) d_k d_k^T $
Mit $d_k = x_(k + 1) - x_k, y_k = D f(x_(k + 1)) - D f(x_k)$,\
wobei $H_0$ eine beliebige spd Matrix und $x_0$ ein beliebiger Startvektor ist.]
Mit dieser Definition erfüllt $H_k$ unsere Bedingungen. Durch passende Wahl einer Schrittweite $alpha_k$, z.B. durch das Liniensuch-Verfahren, entsteht das BFGS-Verfahren.
Die Iterationsvorschrift des BFGS-Verfahrens ist dann gegeben durch:
#definition(title: "BFGS-Verfahren")[$ Phi^"BFGS"_k (x_k) = x_k - alpha_k H_k^(-1) D f(x_k)$]
Diese Informationen stammen aus  @plato_iterative_2021 @ulbrich_unrestringierte_2012.

== Die Finite-Differenzen-Methode
Die Finite-Differenzen-Methode ist eine klassische Methode zur approximativen Lösung partieller Differentialgleichungen.\
Die generelle Form einer partiellen Differentialgleichung (PDG) für eine Funktion $u(x_1,...,x_n)$ sieht wie folgt aus @georgiev_general_2023:
#definition(title:"Partielle Differentialgleichung")[$ F(x_1,...,x_n,u,(partial u)/(partial x_1),...,(partial u)/(partial x_n),(partial^2 u)/(partial x_1^2), (partial^2 u)/(partial x_1 partial x_2),...) = 0 $]
Eine PDG setzt also eine Funktion $u$ mit ihren partiellen Ableitungen in Beziehung. Die Ableitung in Richtung des $i$-ten Einheitsvektors ist wie folgt definiert @denk_funktionen_2011:
#definition(title: [Ableitung in Richtung des $i$-ten Einheitsvektors])[Sei $f: RR^n supset U -> RR $ gegeben, dann ist $(partial f)/(partial x_i): U -> RR$ definiert als:
$ (partial f)/(partial x_i)(x) := lim_(h -> 0) (f(x + h e_i) - f(x))/(h) $]
Das Problem besteht nun darin, eine Funktion $u$ zu finden, welche die PDG erfüllt.\
Zu diesem Zweck werden meist noch zusätzliche Bedingungen an die Randwerte und/oder Anfangswerte gestellt.\
#definition(title:[Randwertproblem])[Es sei $Omega$ ein Gebiet und $partial Omega$ der Rand von $Omega$, dann lautet das Randwertproblem zu $F$ und $g$: $ "finde ein" u: Omega -> RR "so dass gilt" cases(F(x,u,...) = 0 ", " x in Omega without partial Omega, u(x) = g(x) ", " x in partial Omega) $]
#definition(title:[Anfangsrandwertproblem])[Es sei $Omega$ ein Gebiet und $partial Omega$ der Rand von $Omega$, dann lautet das Anfangsrandwertproblem zu $F$ und $g$: $ "finde ein" u: [0,T] times Omega -> RR "so dass gilt" cases(F(t,x,u,...) = 0 ", " x in Omega without partial Omega, u(t,x) = g(t,x) ", " x in partial Omega, u(0,x) = h(x) "," x in Omega)  $]
Ein Beispiel für eine PDG liefert die Burgers-Gleichung@dasari_numerical_2025:
#beispiel(title:"Burgers-Gleichung")[$ (partial u)/(partial t) + u (partial u)/(partial x) = gamma (partial^2 u)/(partial x^2 ), 0 <= x <= 1, 0 <= t <= T, 0 < gamma $]
Die Finite Differenzen Methode basiert auf einer Approximation durch Diskretisierung.
Im Folgenden wird der 1D Fall behandelt, welcher sich allerdings durch komponentenweise Behandlung auf den allgemeinen Fall ausweiten lässt. Diese Informationen stammen aus @barrenechea_finite_2025.\
#definition(title: [Diskretisierung durch ein äquidistantes Gitter])[Sei $Omega = [x_("lower"), x_("upper")]$ ein Gebiet und sei die Gittergröße $n in NN$ gegeben.\
Dann definiert ${x_i}_1^n$, $x_i = x_("lower") + (i-1) d x$, $d x = (x_("upper") - x_("lower"))/(n - 1)$ ein äquidistantes Gitter ]
Mit dieser Grundlage können Finite Differenzen definiert werden:
#definition(title: [Finite Differenzen])[Sei $Omega = [x_("lower"), x_("upper")]$ ein Gebiet, ${x_i}_1^n$ ein äquidistantes Gitter auf $Omega$ und $f: Omega -> RR$ eine Funktion. Dann definieren wir:
- Die Vorwärts-Differenz: $ D^+ f(x_i) = (x_(i + 1) - x_i)/(d x) approx f'(x_i) $
- Die Rückwärts-Differenz: $ D^- f(x_i) = (x_(i) - x_(i - 1))/(d x) approx f'(x_i) $
- Die Zentral-Differenz: $ D^+ f(x_i) = (x_(i + 1) - x_(i - 1))/(2 dot d x) approx f'(x_i) $
- Die Differenz zweiter Ordnung: $ D^+ D^- f(x_i) = (x_(i + 1) - 2 x_i + x_(i - 1))/(d x^2) approx f''(x_i) $]
Die Finite Differenzen Methode ist, nun diese finiten Differenzen als Approximation für alle partiellen Ableitungen in der PDG einzusetzen, die Erfüllung der PDG an jedem diskreten Punkt zu fordern und somit ein Gleichungssystem zu erzeugen mit dessen Hilfe aus den gegebenen Rand- und Anfangswerten die Funktionswerte für die inneren Gitterpunkte bestimmt werden können.\
#definition(title:[explizite Gleichungen und explizite FD-Methoden])[
    Eine Gleichung heißt explizit, wenn die gesuchte Größe isoliert auf einer Seite steht, sonst implizit. Eine Finite-Differenzen-Methode heißt explizit, wenn die Finiten Differenzen so eingesetzt werden, dass ein explizites, lineares Gleichungssystem entsteht.
]
Um mit einem expliziten Verfahren mit steigender Gittergröße eine Konvergenz zur exakten Lösung zu erzielen darf die höchste Geschwindigkeit im System nicht so schnell sein, dass diese in einem Zeitschritt über einen Raumschritt hinaus reicht. Diese Bedingung wurde erstmals 1928 von Richard Courant, Kurt Friedrichs und Hans Lewy beschrieben @courant_uber_1928. Deswegen wurde die Bedingung die CFL-Bedingung genannt.\
Eine grobe Definition sieht wie folgt aus:
#definition(title:[CFL-Bedingung])[$ (u dot d t)/(d x) = c < 1 $
wobei $u$ die Geschwindigkeit, $d t$ die Gitterbreite in der Zeit und $d x$ die Gitterbreite im Raum ist.\
Hierbei wird $c$ die CFL-Zahl oder Courant-Zahl genannt.]<CFL>
== ODIL - Lösen von PDGs durch Optimierung
Die Informationen in diesem Kapitel stammen aus offiziellen Publikationen der Entwickler von ODIL @karnakov_flow_2023 @karnakov_optimizing_2023.

=== Optimierung einer Loss-Funktion
ODIL basiert auf dem "diskretisieren-dann-differenzieren" Ansatz, bei dem eine PDG erst durch eine Diskretisierung wie Finite Differenzen oder Finite Elemente in ein diskretes Modell überführt wird, welches dann benutzt wird um eine Loss-Funktion zu definieren, welche daraufhin differenziert und optimiert wird. Loss-Funktionen sind im Kontext des Machine Learning allgemein bekannt. Im Kontext dieser Arbeit ist folgendes gemeint:
// #definition(title:[Loss-Funktion])[Es sei $Omega = product_(i = 1)^(n) (a_i, b_i) $ ein Gebiet, $partial Omega$ der Rand von $Omega$, $Omega_d subset product_(i = 1)^n (a_i + d x_i ZZ)$ ein Gitter der Größe $N = product_(i = 1)^n {N_i} $ auf $Omega$, $cases(F(x,u,...) = 0 ", " x in Omega without partial Omega, u(x) = g(x) ", " x in partial Omega)$ eine PDG, $u$ die Lösung der PDG und $u |_(Omega_d) in RR^(product_(i = 1)^n N_i)$ die Auswertung von $u$ an jedem Gitterpunkt.\ Eine Funktion $L: RR^(product_(i = 1)^n N_i) -> RR$ heißt Loss-Funktion zu $F$ mit Randbedingung $g$, wenn gilt: $ L(v) prop ||v - u |_(Omega_d)|| $ für eine geeignete Norm $||.||$]
#definition(title:[Auswertung einer Funktion auf einem Gitter])[Es sei $Omega_d$ ein $n$-dimensionales Gitter bestehend aus $N_i$ Punkten in Dimension $x_i$ auf einem Gebiet $Omega$ und $u: Omega -> RR$.\ Dann ist $u |_(Omega_d) in RR^(product_(i = 1)^n N_i)$ mit $" "u |_(Omega_d) := vec(u(x_(1,...,1)),...,u(x_(N_1,...,N_n)))$\ die Auswertung von $u$ auf $Omega_d$.]
#definition(title:[Loss-Funktion])[Es sei $u |_(Omega_d)$ die Auswertung der Lösung $u$ einer PDG auf einem Gitter $Omega_d$.\ Eine Funktion $L: RR^(product_(i = 1)^n N_i) -> RR$ heißt Loss-Funktion zur PDG, wenn gilt: $ L(v) prop 1/2 norm(v - u |_(Omega_d))^2, v in RR^(product_(i = 1)^n N_i) $]<def_loss>
#beispiel(title:[Loss-Funktion der 1D Wellengleichung])[Für die 1D Wellengleichung $ cases((partial^2 u)/(partial t^2) - (partial^2 u)/(partial x^2) = 0 ", " x in Omega without partial Omega, u(x) = g(x) ", " x in partial Omega) $
auf einem 2-dimensionalen Gitter $Omega_d$ sieht eine mögliche Loss-Funktion wie folgt aus:
$ L(u) = sum_((i,n) in Omega_d without partial Omega_d)((u_i^(n-1) - 2 u_i^n + u_i^(n+1))/(d t^2) - (u_(i - 1)^n - 2 u_i^n + u_(i + 1)^n)/(d x^2))^2 + sum_((i,n) in partial Omega_d) (u_i^n - g_i^n)^2 $
]
#anmerkung[In der Praxis wird ein Operator $Phi: RR^(product_(i = 1)^n N_i) -> RR^(product_(i = 1)^n N_i)$
verwendet, welcher dann durch $L(u) = norm(Phi(u))^2$
zur Loss-Funktion konvertiert wird. $Phi$ nimmt auswertungen einer approximativen Lösung der PDG auf einem Gitter entgegen, und weist jeder Gitterzelle einen positiven Wert zu, welcher kleiner wird je besser die übergebene Lösung auf der Zelle die PDG löst.]
ODIL nutzt nun automatic differentiation (AD), eine Technik welche im Bereich des Machine Learning häufig verwendet wird, um automatisch aus der Implementierung der Loss-Funktion ihren Gradienten zu bestimmen.\
Mit Hilfe des Gradienten wird nun in ODIL ein Optimierer, z.B. Gauß-Newton oder L-BFGS-B (die Low memory, Bounded Variante von BFGS) angewandt um die Loss-Funktion zu minimieren und somit gemäß #ref(<def_loss>) eine approximative Lösung der PDG zu bestimmen. In ODIL stehen 4 Grundarten an Optimierern zur Verfügung: Gauß-Newton, BFGS, Adam @kingma_adam_2017 und Gradienten-Abstieg @ulbrich_unrestringierte_2012.

=== mODIL - multiresolution ODIL
Eine weitere Funktionalität, welche das ODIL Framework zur Verfügung stellt ist mODIL. 
// Das Vorgehen bei mODIL ist wie folgt:
// - Es werden m gleichmäßige Gitter der größen $N_1 > ... > N_m$ festgelegt.
// - Es werden lineare Interpolationsoperatoren $T_i$ festgelegt, welche Gitter von größe $N_(i + 1)$ auf $N_i$ interpolieren.
// - Es wird eine neue Loss-Funktion $ L_m(u_1,...,u_m) = u_1 + T_1 u_2 + ... + T_1 ... T_(m - 1) u_m $ definiert und auf dieser wird ODIL ausgeführt.
mODIL arbeitet mit einer Multigrid-Zerlegung. Dafür wird eine Folge an Gittergrößen und gleichmäßigen Gittern definiert.
#definition(title:[mODIL Gittergrößen])[Es sei $M$ die Anzahl an gewünschten Auflösungsstufen und N die maximale gewünschte Auflösung. Dann ist die Folge ${N_i}_(i=1)^M$ definiert als:
$ N/(2^(i - 1)) $]
#definition(title:[Gleichmäßiges Gitter])[Gegeben seien eine Gittergröße $N$ und $Omega = product_(i = 1)^n =[a_i,b_i]$ ein Gebiet. Dann ist das gleichmäßige Gitter $Omega_(d,N)$ auf $Omega$ definiert als:
$ Omega_(d,N) = Omega inter product_(i = 1)^n (a_i + h_i ZZ)," " h_i = (b_i - a_i)/(N - 1) $
]
Diese Werte auf diesen Gittern werden nun per linearer Interpolation auf das größte Gitter interpoliert.
Im Folgenden wird zur Vereinfachung der 1D Fall beschrieben, aber dies lässt sich komponentenweise auf den mehrdimensionalen Fall erweitern.
#definition(title:[Linearer Interpolationsoperator])[Gegeben sei $u|_Omega_(d,N_i)$ die Auswertung einer Funktion $u$ auf einem Gitter $Omega_(d,N_i)$ der Größe $N_i$. Dann ist der lineare Interpolationsoperator von Größe $N_i$ auf $N_(i-1) = 2 N_i$ definiert durch:
$ (T_i u|_Omega_(d,N_i))_(j) = cases((u|_Omega_(d,N_i))_(j) "," j = 2k "," k in NN, ((u|_Omega_(d,N_i))_(j + 1) + (u|_Omega_(d,N_i))_(j - 1))/2 "," j = 2k + 1 "," k in NN) $]
Mit diesen Operatoren ist es nun möglich eine Loss-Funktion für mODIL zu definieren.
#definition(title:[mODIL Loss-Funktion])[Gegeben seien ${N_i}_(i =1)^M, {T_i}_(i = 1)^(M-1)$ und $L_"ODIL"$. Dann ist die Loss-Funktion für mODIL definiert als:
$ L_"mODIL" (u_1,...,u_M) := L(u_1 + T_1 u_2 + T_1 T_2 u_3 + ... + T_1 ... T_(M-1) u_M) $]
Diese Loss-Funktion wird im weiteren Verlauf genau so behandelt, wie die Loss-Funktion in Standard ODIL.
Die Idee hinter mODIL ist es, den Einflussbereich jedes Skalars zu vergrößern und die Propagation von Informationen im System zu beschleunigen um lokale Minima zu vermeiden und die Konvergenz zu beschleunigen @karnakov_solving_2023.

= Experimente
== Vergleich zwischen ODIL und Finite Differenzen
=== Die eindimensionale Wellengleichung
In diesem Kapitel wurde für eine lineare PDG als Beispiel die 1D Wellengleichung gewählt, da diese bereits im offiziellen ODIL Code als Beispiel implementiert wurde @noauthor_cselabodil_2025.
Das ODIL Beispiel `wave.py` implementiert die 1D Wellengleichung als Anfangsrandwertproblem mit Dirichlet Randbedingungen.
#let wave_def_inner = [$(partial^2u)/(partial t^2) - (partial^2 u)/(partial x^2) = 0 ", " 0<=t<=1 ", " -1 <= x <= 1$]
#let wave_def_begin_u = [$u(0,x) = (1 / 10) sum_(i = 1)^5 cos(i pi (x + 0.5)) + cos(i pi (x - 0.5))$]
#let wave_def_begin_ut = [$u_t (0, x) = (1 / 10) sum_(i = 1)^5- i pi sin(i pi (x + 0.5)) + i pi sin(i pi (x - 0.5))$]
#let wave_def_left = [$u(t,-1) = (1 / 10) sum_(i = 1)^5 cos(i pi (-1 - t + 0.5)) + cos(i pi (-1 + t - 0.5))$]
#let wave_def_right = [$u(t,1) = (1 / 10) sum_(i = 1)^5 cos(i pi (1 - t + 0.5)) + cos(i pi (1 + t - 0.5))$]
#definition[$ cases(#colorize(accent_1.darken(30%), wave_def_inner), 
#colorize( accent_2.darken(30%), wave_def_begin_u),
#colorize(accent_2.darken(30%), wave_def_begin_ut),
#colorize(accent_3.darken(30%), wave_def_left),
#colorize(accent_4.darken(30%), wave_def_right)
) $]<awp_wave>
Die exakte Lösung zu diesem Anfangsrandwertproblem ist
#definition[$ u(t,x) = (1 / 10) sum_(i = 1)^5 cos(i pi (x - t + 0.5)) + cos(i pi (x + t - 0.5)) $]<wave_exakt>
#figure(image("img/exact_wave.svg", width: 75%,),caption: [
    Exakte Lösung des Anfangsrandwertproblems der 1D Wellengleichung], placement:{bottom})<wave_exakt_img>
und ist in #ref(<wave_exakt_img>) zu sehen.\ 
Die allgemeine Lösung der 1D Wellengleichung ohne Anfangswert- oder Randbedingungen ist die folgende @georgiev_wave_2023:
#definition[$ u(t,x) = f(x + c t) + g(x - c t), -infinity <= a < x < b <= infinity, t > 0 $
Wobei $c in RR$ und $f,g in cal(C)^2$ gelten muss.\
]<wave_allgemein>
Die Loss-Funktion, welche in `wave.py` optimiert wird ist
#let wave_loss_inner = [$limits(sum)_(n=2)^(N_t - 1) limits(sum)_(i=2)^(N_x - 1) ((u_i^(n + 1) - 2 u_i^n + u_i^(n - 1))/((1/(N_t))^2) - (u_(i + 1)^n - 2 u_i^n + u_(i - 1)^n)/((2/(N_x))^2))^2$]
#let wave_loss_t_1 = [$kappa ^2 limits(sum)_(i=1)^(N_x) (u(0, -1 + (i - 1/2) 2/N_x) + 1/(2 (1/N_t)) u_t (0, -1 + (i - 1/2) 2/N_x) - u_i^1)^2$]
#let wave_loss_t_2 = [$limits(sum)_(i=1)^(N_x) ((u_i^2 - u_i^1 - 1/N_t u_t (1/N_t, -1 + (i - 1/2) 2/N_x))/((1/(N_t))^2) - (u_(i + 1)^1 - 2 u_i^1 + u_(i - 1)^1)/((2/(N_x))^2))^2$]
#let wave_loss_x_1 = [$limits(sum)_(n=2)^(N_t - 1) ((u_1^(n + 1) - 2 u_1^n + u_1^(n - 1))/((1/N_t)^2) - (u_2^n - 2 u_1^n + "extrap"(u_1^n, u_0^n, u((n - 1/2) 1/N_t, -1)))/((2/N_x )^2))^2$]
#let wave_loss_x_N_x = [$limits(sum)_(n=2)^(N_t - 1) ((u_(N_x)^(n + 1) - 2 u_(N_x)^n + u_(N_x)^(n - 1))/((1/N_t)^2) - ("extrap"(u_(N_x - 1)^n, u_(N_x)^n, u((n - 1/2) 1/N_t, 1)) - 2 u_(N_x)^n + u_(N_x - 1)^n )/((2/N_x)^2))^2$]
#definition[$ &L(u_1^1,..., u_(N_x)^(N_t)) = 1/(N_t N_x) (#colorize(accent_1.darken(30%), [$L_"inner" $])  + #colorize(accent_2.darken(30%), [$L_t_1$])  + #colorize(accent_2.darken(30%), [$L_t_2 $])  + #colorize(accent_3.darken(30%), [$L_x_1$]) + #colorize(accent_4.darken(30%), [$L_x_N_x $])),\
&#colorize(accent_1.darken(30%),[$L_"inner" = #wave_loss_inner$]), \
&#colorize(accent_2.darken(30%),[$L_t_1 = #wave_loss_t_1$]),\
&#colorize(accent_2.darken(30%),[$L_t_2 = #wave_loss_t_2$]),\
&#colorize(accent_3.darken(30%),[$L_x_1 = #wave_loss_x_1$]),\
&#colorize(accent_4.darken(30%),[$L_x_N_x = #wave_loss_x_N_x$])$]<wave_loss>
Dabei sind $N_t$ und $N_x$ die Anzahl der Gitterintervalle in Zeit und Raum, auf denen wir approximieren, $kappa$ (im Programmcode `kimps` genannt) ist ein übergebener Faktor um die Stärke des Einflusses der Anfangswerte anzupassen und extrap (im Code `extrap_quadh`) ist eine Funktion, welche quadratisch extrapoliert. 
Die Funktion nimmt den Wert einer Parabel an den Stellen 0, 1 und 1.5 entgegen, und liefert den Wert an der Stelle 2. Dies basiert auf der Formel $f(2) = (f(0) - 6 f(1) + 8 f(1.5))/3$.\
Bei genauerem Betrachten der Loss-Funktion fällt auf, dass jeder Summand, und somit auch die Loss-Funktion $>= 0$ ist.
Jeder Summand entspricht der Diskretisierung einer Bedingung des Anfangsrandwertproblems. Die Zuordnung ist entsprechend farblich markiert. Dabei handelt es sich allerdings nicht genau um die Finite Differenzen Diskretisierung, da in $L_t_1$ erzwungen wird, dass $u_i^1$ mit der Taylor-Approximation ersten Grades von $u$ am Mittelpunkt der Gitterzelle $(i,1)$ übereinstimmt, nicht mit dem Gitterknoten $(i,1)$ wie in der Finite Differenzen Methode. Dieser quadratische Fehler breitet sich auf alle anderen $u_i^n$ aus. Nun fällt auf, dass wenn die Diskretisierung einer Bedingung erfüllt ist, die entsprechende Summe den Wert 0 annimmt. Also werden alle Summanden, und somit auch die Summe 0, wenn alle Diskretisierungen des Anfangsrandwertproblems erfüllt sind,
das heißt für eine bestimmte lineare Approximation der Finite Differenzen Lösung.
// #theorem(title:[ODIL-Loss-Funktion und Finite Differenzen Lösung])[Sei $L$ eine ODIL-Loss-Funktion zu einem Anfangsrandwertproblem, und $u_j^i, 1 <= i <= N_t, 1 <= j <= N_x$ die Finite Differenzen Lösung des Anfangsrandwertproblems. Dann gilt $ L(u_1^1,..., u_(N_x)^(N_t)) = 0 $
// in exakter Arithmetik.]
=== Experimente 1&2: ODIL auf der 1D Wellengleichung und Vergleich zu Finite Differenzen
Wie bereits in #ref(<CFL>) beschrieben muss für Konvergenz zur exakten Lösung bei der Finite Differenzen Methode die CFL-Bedingung eingehalten werden. Diese wurde in den wissenschaftlichen Arbeiten über ODIL @karnakov_flow_2023 @karnakov_optimizing_2023 @karnakov_solving_2023 jedoch nicht erwähnt.
Das wirft die Frage auf, ob diese bei ODIL noch immer eine große Rolle spielt.
Um dies zu testen wurde die Finite Differenzen Methode für genau dasselbe Anfangsrandwertproblem wie im ODIL Beispiel implementiert @s6nistam_s6nistamseminar_odil_2025 und beide Methoden wurden für verschiedene Gittergrößen und CFL-Zahlen ausgeführt und verglichen. Dieses Experiment wurde mit 2 verschiedenen Optimierern durchgeführt um deren Verhalten in ODIL zu analysieren und um zu prüfen, ob diese sich in Bezug auf die CFL-Bedingung unterschiedlich verhalten.
// #anmerkung()[ODIL rechnet auf den Quadraten des Gitters, während die Finite Differenzen Methode normalerweise auf den Knoten des Gitters rechnet. Um Unterschiede zu minimieren wurde deshalb die Finite Differenzen Methode so angepasst, dass diese ebenfalls auf den Quadraten des Gitters rechnet. Die Korrektheit der Implementation wurde durch einen Test der Estimated Order of Convergence (EOC) geprüft.]

==== Experiment 1: ODIL mit Gauß-Newton-Verfahren
Im ersten Experiment kam als Optimierer in ODIL das Gauß-Newton-Verfahren zum Einsatz, welches signifikant schneller ist als L-BFGS, allerdings kein mODIL unterstützt @karnakov_flow_2023.
Die Gitter wurden so gewählt, dass die Anzahl der Intervalle in Raum und Zeit jeweils Zweierpotenzen sind, um den Unterschied zu Experiment 2 gering zu halten, wo dies für mODIL notwendig ist, und um einen großen Bereich an Werten abzudecken.
Zum Testen der CFL-Bedingung ist allerdings nur der Fall $N_t <= N_x$ relevant, da die Wellengeschwindigkeit in der betrachteten PDG 1 ist.
Die Multigrid-Option von ODIL wurde für dieses Experiment deaktiviert, da diese Gauß-Newton nicht unterstützt.
Da bei iterativen Verfahren die Startlösung eine signifikante Rolle spielt, wurden verschiedene Startlösungen probiert:
- $u_0 = 0$
- die Finite Differenzen Lösung: $u_0 = u_"FD"$
- Standardnormalverteilte Startlösung: $u_0 tilde cal(N)(0,1)$
- Gleichverteilte Startlösung: $u_0 tilde cal(U)(-1,1)$
Aufgrund der schnellen Konvergenz von ODIL mit Gauß-Newton-Verfahren wurde die Anzahl der Iterationen auf 10 festgelegt, da dies reicht um entweder klare Konvergenz oder klare Divergenz zu erzielen.
Ansonsten wurden die Standardwerte von ODIL bzw. dem bereits implementierten Beispiel beibehalten. Dies inkludiert $kappa = 1$.
==== Experiment 2: ODIL mit L-BFGS-B
Im Gegensatz zum Gauß-Newton-Verfahren ermöglicht L-BFGS-B die Benutzung der Multigrid-Option von ODIL.
Deswegen wurde ihr Einfluss im zweiten Experiment getestet.
Die maximale Anzahl an Iterationen wurde auf 100 000 festgelegt, um bei den gewählten Gittergrößen in fast jedem Fall maximale Genauigkeit zu erreichen. Wenn der Gradient der Loss-Funktion einen Betrag von $10^4 epsilon_M$ unterschritten hat, wobei $epsilon_M$ die Maschinengenauigkeit ist, wurde das Verfahren vorzeitig abgebrochen.
Alle anderen Konfigurationen entsprechen denen in Experiment 1.

== Anwendung von ODIL auf nichtlineare PDGs
Das Gauß-Newton-Verfahren löst in jeder Iteration ein lineares Gleichungssystem exakt. Dies wirft die Frage auf, wie sich ODIL auf nichtlinearen PDGs verhält.
=== Die 1D Burgers-Gleichung
Um das Verhalten von ODIL auf nichtlinearen PDGs zu testen wurde ein Beispiel geschrieben, welches ODIL auf die Burgers-Gleichung anwendet, da es bis zu diesem Zeitpunkt noch kein solches Beispiel gab.
Als Anfangsrandwertproblem wurde nun die 1D Burgers-Gleichung @dasari_numerical_2025 mit Dirichlet Randbedingungen gewählt:
#let burgers_def_inner = [$(partial u)/(partial t) + u (partial u)/(partial x) = gamma (partial^2 u)/(partial x^2) " ," 0 <= x <= 1 ", " 0 <= t <= 10 " ," 0 < gamma$]
#let burgers_def_begin_u = [$u(0,x) = (2 gamma pi sin(pi x))/(a + cos(pi x))  " ," 0 < a$]
#let burgers_def_begin_ut = [$u_t (0,x) = -(2 gamma^2 pi^3 a sin(pi x))/((a + cos(pi x))^2)$]
#let burgers_def_left = [$u(t, 0) = 0$]
#let burgers_def_right = [$u(t,1) = 0$]
#definition[$ cases(#colorize(accent_1.darken(30%), burgers_def_inner), 
#colorize( accent_2.darken(30%), burgers_def_begin_u),
#colorize(accent_2.darken(30%), burgers_def_begin_ut),
#colorize(accent_3.darken(30%), burgers_def_left),
#colorize(accent_4.darken(30%), burgers_def_right)
) $]<awp_burgers>
#figure(image("img/exact_burgers.svg", width: 75%,),caption: [Exakte Lösung des Anfangsrandwertproblems der 1D Burgers-Gleichung], placement:{bottom})<burgers_exakt_img>
Das $gamma$ legt dabei die Viskosität des Systems fest und $a$ ist ein Parameter für die Form an $t = 0$.\
Für $gamma = 0.02, a = 2$ sieht die exakte Lösung aus wie in #ref(<burgers_exakt_img>) und wird im Allgemeinen durch folgende Formel beschrieben:
#definition[$ u(t,x) = (2 gamma pi e^(-pi^2 gamma t) sin(pi x))/(a + e^(-pi^2 gamma t) cos(pi x)) $]<burgers_exakt>
Um dieses Anfangsrandwertproblem per ODIL zu lösen wurde nun die folgende Loss-Funktion implementiert:
#let burgers_loss_inner = [$sum_(n=1)^(N_t - 1) sum_(i=2)^(N_x - 1) (F D(u_i^(n + 1), u_i^n, u_(i + 1)^n, u_(i - 1)^n))^2$]
#let burgers_loss_t_1 = [$kappa^2 sum_(i=1)^(N_x) (u(0, (i - 1/2) 1/N_x) + 1/(2 (10/N_t)) u_t (0, (i - 1/2) 1/N_x) - u_i^1)^2$]
#let burgers_loss_x_1 = [$sum_(n=1)^(N_t - 1) (F D(u_1^(n + 1), u_1^n, u_2^n, "extrap"(u_1^n, u_0^n, u((n - 1/2) 10/N_t, -1))))^2$]
#let burgers_loss_x_N_x = [$sum_(n=1)^(N_t - 1) (F D(u_(N_x)^(n + 1), u_(N_x)^n, "extrap"(u_(N_x - 1)^n, u_(N_x)^n, u((n - 1/2) 10/N_t, 1)), u_(N_x - 1)^n))^2$]
#let burgers_loss_fd = [$$]
#definition[$ &L(u_1^1,..., u_(N_x)^(N_t)) = 1/(N_t N_x) (#colorize(accent_1.darken(15%), [$L_"inner" $])  + #colorize(accent_2.darken(15%), [$L_t_1$]) + #colorize(accent_3.darken(15%), [$L_x_1$]) + #colorize(accent_4.darken(25%), [$L_x_N_x $])),\
&#colorize( accent_1.darken(30%), [$L_"inner" = #burgers_loss_inner$]), \
&#colorize( accent_2.darken(30%), [$L_t_1 = #burgers_loss_t_1$]),\
&#colorize( accent_3.darken(30%),[$L_x_1 = #burgers_loss_x_1$]),\
&#colorize( accent_4.darken(30%),[$L_x_N_x = #burgers_loss_x_N_x$])\
&F D(a,b,c,d) = (a - b )/(10/(N_t)) + b (c - d)/(2 1/N_x) - (c - 2 b + d)/((1/(N_x))^2) $]
$kappa, N_t, N_x$ und extrap sind hierbei genau wie in #ref(<wave_loss>).
=== Experimente 3&4: ODIL auf der Burgers-Gleichung
Eine Implementierung einer Finite Differenzen Methode für eine nichtlineare PDG wie die Burgers-Gleichung geht über den Rahmen dieser Seminararbeit hinaus.
Somit wurde die Burgers-Gleichung auf andere Weise untersucht. Um trotzdem die CFL-Bedingung untersuchen zu können wird die CFL-Zahl im Folgenden wie folgt definiert:
#definition[$ "CFL" = max_(t in [0,T], x in Omega) |u(t,x)| (d t)/(d x) $]
Durch Abschätzung von oben erhalten wir im Fall $a > 1$ aus #ref(<burgers_exakt>) $abs(u(t,x)) < abs((2 gamma pi)/(a - 1)) < abs((10 gamma)/(a - 1))$.
Deswegen wurde die CFL-Zahl um Rechnungen einfacher zu machen gewählt als
#definition[$ "CFL" = abs((10 gamma)/(a - 1)) (d t)/(d x) = (100 gamma N_x)/(abs(a - 1) N_t) $]<cfl_burgers_abgeschätzt>
Nun konnten 2 Experimente durchgeführt werden. Ein Test der CFL-Bedingung analog zu Experimenten 1 und 2,
und ein Test der numerischen Stabilität bei Variation von $gamma$ und $a$.
==== Experiment 3: CFL-Bedingung der Burgers-Gleichung in ODIL
Bei diesem Experiment wurden $N_t$ und $N_x$ genau so gewählt wie in Experimenten 1 und 2,
$gamma$ und $a$ wurden genau so gewählt wie in @dasari_numerical_2025, also als $gamma = 0.02, a = 2$. Somit gilt $"CFL" = (2 N_x)/N_t$. Im Gegensatz dazu galt in den Experimenten 1 und 2 $"CFL" = N_x/(2 N_t)$. Dieses Experiment wurde sowohl mit dem Gauß-Newton-Verfahren als auch mit L-BFGS-B durchgeführt, und entsprechend die Parameter aus Experiment 1 bzw. Experiment 2 übernommen.
==== Experiment 4: Numerische Stabilität von ODIL auf der Burgers-Gleichung bei Variation von $gamma$ und $a$
Laut Voraussetzung in @dasari_numerical_2025 gilt $0 < a$. Im Fall $a < 1$ entstehen Unstetigkeiten in der exakten Lösung. Des Weiteren wäre $a = 1$ numerisch instabil aufgrund #ref(<cfl_burgers_abgeschätzt>).
Deswegen wurden die Werte von $a$ um ein weites Spektrum an Werten abzudecken, so gewählt, dass $a-1$ Zweierpotenzen sind und die von $gamma$ als Zweierpotenzen dividiert durch 100, um im Durchschnitt das Verhältnis $(a - 1)/gamma = 100$ zu erhalten und somit die Variation der CFL-Zahl möglichst klein zu halten. Aus selbigen Grund wurde das Verhältnis $N_t = 8 N_x$ gewählt, um im Durchschnitt eine CFL-Zahl von $1/8$ zu erzielen.
Als eine angemessene Auflösung wurden nun $N_t = 512$ und $N_x = 64$ gewählt. Dieses Experiment wurde ebenfalls sowohl mit Gauß-Newton-Verfahren als auch mit L-BFGS-B durchgeführt und die sonstigen Parameter wurden wieder aus Experimenten 1 und 2 übernommen.
= Ergebnisse
== Vergleich zwischen ODIL und Finite Differenzen
=== Unterschiede bei der Anwendung des Gauß-Newton-Verfahrens
Das Gauß-Newton-Verfahren wird in ODIL angewandt, indem die Operator-Funktion $Phi$ (`operator_wave` im Code) als $r$ in #ref(<def_gauß_newton>) verwendet wird. Hierzu wird sie in jeder Iteration $i+1$ linearisiert, also durch eine Taylor-Approximation ersten Grades $ Phi(u) approx J (u - u_i) + Phi_"flat" (u_i) $
ersetzt, wobei $J$ die Jacobi Matrix von $Phi$ ist ($J$ ist konstant, da $Phi$ linear ist), $Phi_"flat"$ die mit der Umformung $ RR^(N_t times N_x) -> RR^(N_t dot N_x)$ verknüpfte Version von $Phi$ ist und $u_i$ die aktuelle Zwischenlösung ist.
Die Ergebnisse sehen wie folgt aus:
#let newton_odil_results = csv("./data/Experiment 1.txt", delimiter: " ")
#let newton_odil_results_sci = convert-csv-to-sci(newton_odil_results)
#set-num(digits: 2)
#set-round(mode: "places", precision: 2)
#table5col(..newton_odil_results_sci.flatten())
#subfigure(
    figure(crop(image("/img/Experiment 1/16 16.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 16$]),<wave_newton_16_16>, 
    figure(crop(image("/img/Experiment 1/16 32.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 32$]),<wave_newton_16_32>, 
    figure(crop(image("/img/Experiment 1/32 32.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 32$]),<wave_newton_32_32>, 
    figure(crop(image("/img/Experiment 1/16 64.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 64$]),<wave_newton_16_64>, 
    figure(crop(image("/img/Experiment 1/32 64.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 64$]),<wave_newton_32_64>, 
    figure(crop(image("/img/Experiment 1/64 64.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 64$]),<wave_newton_64_64>, 
    figure(crop(image("/img/Experiment 1/16 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 128$]),<wave_newton_16_128>, 
    figure(crop(image("/img/Experiment 1/32 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 128$]),<wave_newton_32_128>, 
    figure(crop(image("/img/Experiment 1/64 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 128$]),<wave_newton_64_128>, 
    figure(crop(image("/img/Experiment 1/128 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 128, N_x = 128$]),<wave_newton_128_128>, 
    figure(crop(image("/img/Experiment 1/16 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 256$]),<wave_newton_16_256>, 
    figure(crop(image("/img/Experiment 1/32 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 256$]),<wave_newton_32_256>, 
    figure(crop(image("/img/Experiment 1/64 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 256$]),<wave_newton_64_256>, 
    figure(crop(image("/img/Experiment 1/128 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 128, N_x = 256$]),<wave_newton_128_256>, 
    figure(crop(image("/img/Experiment 1/256 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 256, N_x = 256$]),<wave_newton_256_256>, 
    caption:[ODIL mit Gauß-Newton-Verfahren und verschiedenen Gittern],
    columns: (1fr, 1fr, 1fr)
)
Die einzelnen Abbildungen sind wie folgt strukturiert:
Links ist die von ODIL generierte Lösung abgebildet, in der Mitte die Finite Differenzen Lösung und rechts die exakte Lösung. Die Horizontale Achse ist die $x$-Achse und die vertikale Achse ist die $t$-Achse. Ganz rechts befinden sich Schnitte der 3 Lösungen auf Höhe der Pfeile. Diese sind durch die oben angegebenen Farben voneinander unterschieden.\
In den Abbildungen sind 3 Fälle zu erkennen:
1. Konvergenz zur exakten Lösung der Normalengleichung:\
   Zu sehen in #ref(<wave_newton_16_16>), #ref(<wave_newton_16_32>, supplement: ""), #ref(<wave_newton_32_32>, supplement: ""),
    #ref(<wave_newton_32_64>, supplement: ""), #ref(<wave_newton_64_64>, supplement: "")
    #ref(<wave_newton_64_128>, supplement: ""), #ref(<wave_newton_128_128>, supplement: "")
    #ref(<wave_newton_128_256>, supplement: "") und #ref(<wave_newton_256_256>, supplement: "").\
    Dieser Fall tritt auf, wenn die CFL-Bedingung $"CFL" <= 1$ eingehalten wird, und für die Konditionszahl $kappa_2 (J^T J) < 10^20$ gilt.
2. In Fällen wo die CFL-Bedingung nicht oder nur knapp eingehalten wird und die Konditionszahl über $10^20$ liegt, existiert trotzdem ein lokales Minimum, gegen welches das Gauß-Newton-Verfahren in vielen Fällen konvergiert. Dies ist zum Beispiel in
  #ref(<wave_newton_16_128>),  #ref(<wave_newton_32_128>, supplement: ""),  #ref(<wave_newton_32_256>, supplement: "") und  #ref(<wave_newton_64_256>, supplement: "") der Fall.
3. Zuletzt existiert auch der Fall, dass die CFL-Bedingung nicht eingehalten wird, die Konditionszahl über $10^20$ liegt und das Gauß-Newton-Verfahren divergiert. Dies passiert trotz der Linearität der Loss-Funktion aufgrund der schlechten Kondition der Matrix $J^T J$. Beispiele für diesen Fall sind #ref(<wave_newton_16_64>) und #ref(<wave_newton_16_256>, supplement: "").
Ob Fall 2 oder 3 eintritt hängt stark von der benutzten Startlösung ab. Für $u = 0$ konvergiert das Gauß-Newton-Verfahren häufig, da 0 die triviale Lösung der 1D Wellengleichung ist, somit der $L_"inner"$ Term in #ref(<wave_loss>) sehr klein wird und somit die ganze Loss Funktion einen kleinen Wert annimmt, wodurch nah an der optimalen Lösung gestartet wird. Auch das Nutzen der exakten Lösung oder der Finite Differenzen Lösung als Startlösung erzielt keine konsistent besseren Ergebnisse.\
Es lassen sich einige Fälle finden, in denen ODIL mit Gauß-Newton-Verfahren eine bessere Lösung liefert als die Finite Differenzen Methode, allerdings beweist #ref(<wave_newton_16_32>), dass es auch Fälle gibt, in denen die Finite Differenzen Methode eine bessere Lösung liefert.
Das Gauß-Newton-Verfahren löst bei exakter Rechnung lineare Probleme in einem Schritt exakt. Da ODIL allerdings die Normalengleichung numerisch löst und durch die schlechte Kondition des Normalengleichungssystems bleibt ein Rest-Fehler bestehen oder es kann eine Divergenz passieren.
#anmerkung[ODIL mit Gauß-Newton-Verfahren würde auch im Fall exakter Rechnung nicht die exakte Lösung des Anfangsrandwertproblems liefern,
da in der Loss-Funktion mit einer Taylor-Approximation ersten Grades approximiert wurde.]
=== Ausgleich der CFL-Bedingung durch Iterationen im BFGS-Verfahren
Im Gegensatz zum Gauß-Newton-Verfahren löst das BFGS-Verfahren lineare Probleme nicht exakt.
Dies hat im Fall von ODIL nützliche Auswirkungen.
Im Gegensatz zum Gauß-Newton-Verfahren springt das BFGS-Verfahren nicht direkt in der ersten Iteration in die Nähe der exakten Lösung der Normalengleichung,
welche durch die Kondition mit Fehler kontaminiert ist,
sondern nähert sich mit Hilfe eines Liniensuchverfahrens in kleinen Schritten einer guten Lösung.
In Folge dessen, sehen die Ergebnisse von Experiment 2 wie folgt aus:
#let bfgs_odil_results = csv("./data/Experiment 2.txt", delimiter: " ")
#let bfgs_odil_results_sci = convert-csv-to-sci(bfgs_odil_results)
#set-num(digits: 2)
#set-round(mode: "places", precision: 2)
#subfigure(
    figure(crop(image("/img/Experiment 2/16 16.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 16$]),<wave_bfgs_16_16>, 
    figure(crop(image("/img/Experiment 2/16 32.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 32$]),<wave_bfgs_16_32>, 
    figure(crop(image("/img/Experiment 2/32 32.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 32$]),<wave_bfgs_32_32>, 
    figure(crop(image("/img/Experiment 2/16 64.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 64$]),<wave_bfgs_16_64>, 
    figure(crop(image("/img/Experiment 2/32 64.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 64$]),<wave_bfgs_32_64>, 
    figure(crop(image("/img/Experiment 2/64 64.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 64$]),<wave_bfgs_64_64>, 
    figure(crop(image("/img/Experiment 2/16 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 128$]),<wave_bfgs_16_128>, 
    figure(crop(image("/img/Experiment 2/32 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 128$]),<wave_bfgs_32_128>, 
    figure(crop(image("/img/Experiment 2/64 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 128$]),<wave_bfgs_64_128>, 
    figure(crop(image("/img/Experiment 2/128 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 128, N_x = 128$]),<wave_bfgs_128_128>, 
    figure(crop(image("/img/Experiment 2/16 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 256$]),<wave_bfgs_16_256>, 
    figure(crop(image("/img/Experiment 2/32 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 256$]),<wave_bfgs_32_256>, 
    figure(crop(image("/img/Experiment 2/64 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 256$]),<wave_bfgs_64_256>, 
    figure(crop(image("/img/Experiment 2/128 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 128, N_x = 256$]),<wave_bfgs_128_256>, 
    figure(crop(image("/img/Experiment 2/256 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 256, N_x = 256$]),<wave_bfgs_256_256>, 
    caption:[ODIL mit L-BFGS-B und verschiedenen Gittern],
    columns: (1fr, 1fr, 1fr)
)
#table4col(..bfgs_odil_results_sci.flatten())
Wie eindeutig zu erkennen ist, liefert ODIL mit L-BFGS-B für genügend großes Gitter und Startlösung $u = 0$ immer gute Ergebnisse und ist dazu in der Lage, die CFL-Bedingung zu ignorieren. Dies kommt allerdings zu Kosten der Laufzeit. Je größer das Gitter und je größer die CFL-Zahl, umso mehr Iterationen sind notwendig um maximale Genauigkeit zu erreichen. Durch die kleinen Schritte im BFGS-Verfahren hat die Startlösung einen großen Einfluss auf die Anzahl der benötigten Iterationen bis maximale Genauigkeit erreicht wird. Eine zufällige Startlösung führt zu großem Rauschen in der Lösung, welches nur langsam verschwindet. Das Benutzen der exakten Lösung oder einer FD Lösung welche die CFL-Bedingung erfüllt führt zu einer starken Beschleunigung. Eine FD Lösung, welche die CFL-Bedingung nicht erfüllt, kann durch den Diskretisierungsfehler zu einer schlechten Lösung führen, welche allerdings ein lokales Minimum der Loss-Funktion ist. Ebenfalls können zu viele Iterationen nach dem Erreichen maximaler Genauigkeit dazu führen, dass L-BFGS-B die gefundene Lösung verlässt, und zu einem anderen Minimum mit geringerem Loss konvergiert, welches allerdings weiter von der exakten Lösung abweicht. Aus diesem Grund wurden die Verfahren der in der Tabelle gezeigten Lösungen nach 100 000 Iterationen abgebrochen. Deswegen haben allerdings manche Beispiele nicht ihre maximale Genauigkeit erreicht. Die Multigrid-Option sorgt nicht für Unterschiede in Genauigkeit oder Erscheinungsbild der generierten Lösung, aber beschleunigt die Konvergenz zu dieser.

== Anwendung von ODIL auf nichtlineare PDGs
=== Einfluss der Gittergröße bei der Burgers-Gleichung
Bei der Burgers-Gleichung verhält sich ODIL mit Gauß-Newton-Verfahren stark anfällig für die CFL-Bedingung. Die CFL-Zahl musste extrem klein gewählt werden, um überhaupt Konvergenz mit dem Gauß-Newton-Verfahren zu erzielen. Die besten erzielten Ergebnisse sind in #ref(<burgers_newton>) zu sehen.\
#subfigure(
    figure(crop(image("/img/Experiment 3/128 16.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 128, N_x = 16$]),<burgers_newton_128_16>, 
    figure(crop(image("/img/Experiment 3/256 16.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 256, N_x = 16$]),<burgers_newton_256_16>, 
    figure(crop(image("/img/Experiment 3/256 32.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 256, N_x = 32$]),<burgers_newton_256_32>,
    caption:[ODIL mit Gauß-Newton-Verfahren auf der Burgers-Gleichung],
    columns: (1fr, 1fr, 1fr),
    label: <burgers_newton>
)\
L-BFGS-B hingegen liefert genau wie bei Experiment 2 mit $u = 0$ als Startlösung auf jeder getesteten Gittergröße ein sehr gutes Ergebnis, braucht aber erneut sehr lange zur Konvergenz. Einige Beispiele sind in #ref(<burgers_bfgs>) zu sehen.\
#subfigure(
    figure(crop(image("/img/Experiment 3/16 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 256$]),<burgers_bfgs_16_256>, 
    figure(crop(image("/img/Experiment 3/64 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 256$]),<burgers_bfgs_64_256>,
    figure(crop(image("/img/Experiment 3/256 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 256, N_x = 256$]),<burgers_bfgs_256_256>,
    caption:[ODIL mit Gauß-Newton-Verfahren auf der Burgers-Gleichung],
    columns: (1fr, 1fr, 1fr),
    label: <burgers_bfgs>
)\

=== Einfluss von gleichungsspezifischen Parametern auf Ergebnisqualität mit ODIL
Die Ergebnisse von Experiment 4 sind unter Anbetracht der Ergebnisse von Experiment 3 keine große Überraschung. Mit dem Gauß-Newton-Verfahren verhält ODIL sich weiterhin sehr empfindlich gegenüber der CFL-Bedingung und L-BFGS-B liefert weiterhin mit Startlösung $u = 0$ unabhängig von der Wahl der Parameter gute Ergebnisse. Ein interessanter Fakt hat sich allerdings herausgestellt. Je größer $gamma$ gewählt wurde, bzw. je kleiner $a$ gewählt wurde, umso mehr Iterationen benötigte L-BFGS-B, um maximale Genauigkeit zu erreichen. Dies passt sehr gut zu #ref(<cfl_burgers_abgeschätzt>) und impliziert, dass die CFL-Zahl einen direkten Einfluss auf die benötigte Anzahl an Iterationen von L-BFGS-B hat.
= Fazit
== Bewertung der Ergebnisse
Insgesamt stellt sich ODIL als sehr interessantes Framework heraus, mit der besonderen Eigenschaft, die CFL-Bedingung bei expliziten Finite Differenzen Methoden zu umgehen. Dies funktioniert für das Gauß-Newton-Verfahren aber nur für lineare PDGs, bei guter Wahl einer Startlösung und zu einem gewissen Ausmaß. L-BFGS-B hingegen ist robuster. Mit $u = 0$ als Startlösung stellt es sich als sehr gutes Werkzeug heraus, vor allem mit der Beschleunigung durch Multigrid. Es muss bei der Nutzung von L-BFGS-B nur darauf geachtet werden, nicht weitaus mehr Iterationen auszuführen als benötigt. Dafür könnte das Aufstellen einer geeigneten Abbruchbedingung hilfreich sein.
== Ausblick
Beim Schreiben dieser Seminararbeit sind einige Ansätze aufgefallen, an denen man für eine Folgearbeit ansetzen könnte.
=== Experimente auf 1D Shallow Water Equations
Die Shallow Water Equations sind ein System an nichtlinearen partiellen Differentialgleichungen. Diese werden in dem Fachbereich, in dem diese Seminararbeit entstanden ist häufig benutzt. Es könnte also interessant sein, das Verhalten von ODIL auf diesen zu untersuchen.

=== ODIL Fähigkeiten für inverse Probleme und schlecht gestellte Probleme
Ein großer Punkt mit dem ODIL beworben wird, welcher allerdings den Rahmen dieser Arbeit sprengt, ist die Fähigkeit ODILs, inverse Probleme oder Probleme mit unvollständigen Anfangs- bzw. Randbedingungen zu lösen. Diese genauer zu untersuchen könnte sehr interessant sein.

=== ODIL in Julia implementieren
Der Fachbereich in dem diese Arbeit entstanden ist entwickelt ein Julia-Framework namens Trixi, welches ebenfalls zum Lösen von partiellen Differentialgleichungen gemacht ist. ODIL als Löser in diesem Framework zu ergänzen wäre sehr praktisch und könnte zu weiteren Erkenntnissen führen.

=== Gewichtete Summen in Loss-Funktion
Die Loss-Funktion in dem betrachteten ODIL Beispiel besitzt einen Faktor $kappa$, welcher den Einfluss der Startbedingungen verstärken oder abschwächen kann. Es könnte interessant sein, einen solchen ebenfalls für die Randbedingungen und die Diskretisierung der PDG einzuführen und verschiedene Kombinationen dieser Faktoren auszuprobieren.

== Kritikpunkte
Im Verlauf dieser Arbeit wurde ODIL nur auf expliziten Diskretisierungen betrachtet, weil die CFL-Bedingung nur bei diesen eine Rolle spielt. Dabei sind interessante theoretische Ergebnisse entstanden. Allerdings entsteht durch das Anwenden von ODIL mehr Rechenaufwand, weswegen sich die Frage stellt, ob und in welchen Fällen es sich lohnt, ODIL auf einer expliziten Diskretisierung zu verwenden, anstatt eine implizite Diskretisierung zu verwenden. ODIL selbst kann auch mit impliziten Diskretisierungen verwendet werden. Dies wirft zusätzlich die Frage auf, wie sich normale implizite Verfahren im Vergleich zu implizitem ODIL verhalten.
#pagebreak()
#bibliography("Seminar ODIL.bib")