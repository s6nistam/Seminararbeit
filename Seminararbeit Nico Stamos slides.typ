#import "/utils.typ": *
#set text(lang: "de")

#show: show-theorion

#show: slides.with(
    title: [Einführung in ODIL],
    subtitle: [Analyse und Vergleich optimierungsbasierter und klassischer numerischer Verfahren zur Lösung partieller Differentialgleichungen],

    author: "Nico Stamos",
    email: "nico.stamos@alumni.fh-aachen.de",
)
= Motivation und Einleitung

== Lösen von partiellen Differentialgleichungen
#definition(title:"Partielle Differentialgleichung")[$ F(x_1,...,x_n,u,(partial u)/(partial x_1),...,(partial u)/(partial x_n),(partial^2 u)/(partial x_1^2), (partial^2 u)/(partial x_1 partial x_2),...) = 0 $]
- Partielle Differentialgleichung (auch PDG oder PDE) setzt Funktion $u$ mit partiellen Ableitungen in Beziehung
- PDGs wichtig in Physik
    - Insbesondere Erhaltungsgleichungen
#beispiel(title:"Burgers-Gleichung")[$ (partial u)/(partial t) + u (partial u)/(partial x) = gamma (partial^2 u)/(partial x^2 ), 0 <= x <= 1, 0 <= t <= T, 0 < gamma $]
- Burgers-Gleichung @dasari_numerical_2025 kann Schockwellen in viskoser Flüssigkeit beschreiben
- Existieren bereits mehrere Lösungsansätze
    - Finite Differenzen Methode
    - Finite Elemente Methode
    - Finite Volumen Methode
- Klassische Ansätze haben Schwierigkeiten
    - Fehlende Werte für Anfangs- oder Randbedingungen
    - Bindung an CFL-Bedingung bei expliziter Implementierung

#pagebreak()
== ODIL- Optimizing a Discrete Loss
- 2022 von Petr Karnakova, Sergey Litvinova, und Petros Koumoutsakos entwickelt @karnakov_flow_2023 @karnakov_optimizing_2023

- Basiert auf "diskretisieren-dann-differenzieren" Ansatz
    - Überführung in diskretes Modell
    - Aufstellung Loss-Funktion
    - Optimierung Loss-Funktion
#definition(title:[Loss-Funktion])[Es sei $u |_(Omega_d)$ die Auswertung der Lösung $u$ einer PDG auf einem Gitter $Omega_d$.\ Eine Funktion $L: RR^(product_(i = 1)^n N_i) -> RR$ heißt Loss-Funktion zur PDG, wenn gilt: $ L(v) prop 1/2 norm(v - u |_(Omega_d))^2, v in RR^(product_(i = 1)^n N_i) $]<def_loss>
#beispiel(title:[Loss-Funktion der 1D Wellengleichung])[Für die 1D Wellengleichung $ cases((partial^2 u)/(partial t^2) - (partial^2 u)/(partial x^2) = 0 ", " x in Omega without partial Omega, u(x) = g(x) ", " x in partial Omega) $
auf einem 2-dimensionalen Gitter $Omega_d$ sieht eine mögliche Loss-Funktion wie folgt aus:
$ L(u) = sum_((i,n) in Omega_d without partial Omega_d)((u_i^(n-1) - 2 u_i^n + u_i^(n+1))/(d t^2) - (u_(i - 1)^n - 2 u_i^n + u_(i + 1)^n)/(d x^2))^2 + sum_((i,n) in partial Omega_d) (u_i^n - g_i^n)^2 $
]
- In Praxis: $Phi: RR^(product_(i = 1)^n N_i) -> RR^(product_(i = 1)^n N_i)$ mit $L(u) = norm(Phi(u))^2$
- Automatic differentiation (AD) bestimmt Gradienten aus Implementierung der Loss-Funktion
- ODIL bietet 4 Grundarten an Optimierern
    - Gauß-Newton
    - BFGS
    - Adam @kingma_adam_2017
    - Gradienten-Abstieg @ulbrich_unrestringierte_2012

- mODIL als Beschleunigung durch Multigrid-Zerlegung
    - Zerlegung des Gitters in geschachtelte Hierarchie von Gittern
    - Neue Loss-Funktion durch Anwendung der Loss-Funktion auf Multigrid
    - Keine eindeutige Darstellung der Lösung mehr
#pagebreak()
#definition(title:[mODIL Loss-Funktion])[Gegeben seien ${T_i}_(i = 1)^(M-1)$ lineare Interpolations-Operatoren und $L_"ODIL"$. Dann ist die Loss-Funktion für mODIL definiert als:
$ L_"mODIL" (u_1,...,u_M) := L_"ODIL" (u_1 + T_1 u_2 + T_1 T_2 u_3 + ... + T_1 ... T_(M-1) u_M) $]
- Ziel: ODIL verstehen und Eigenschaften analysieren
- Insbesondere: ODIL unabhängig von CFL-Bedingung?
#pagebreak()
= Experimente
== Vergleich zwischen ODIL und Finite Differenzen
- Anpassungen an bereits existierendes ODIL Beispiel @noauthor_cselabodil_2025
- 1D Wellengleichung 
    - Anfangsrandwertproblem
    - Dirichlet Randbedingungen

#let wave_def_inner = [$(partial^2u)/(partial t^2) - (partial^2 u)/(partial x^2) = 0 ", " 0<=t<=1 ", " -1 <= x <= 1$]
#let wave_def_begin_u = [$u(0,x) = (1 / 10) sum_(i = 1)^5 cos(i pi (x + 0.5)) + cos(i pi (x - 0.5))$]
#let wave_def_begin_ut = [$u_t (0, x) = (1 / 10) sum_(i = 1)^5- i pi sin(i pi (x + 0.5)) + i pi sin(i pi (x - 0.5))$]
#let wave_def_left = [$u(t,-1) = (1 / 10) sum_(i = 1)^5 cos(i pi (-1 - t + 0.5)) + cos(i pi (-1 + t - 0.5))$]
#let wave_def_right = [$u(t,1) = (1 / 10) sum_(i = 1)^5 cos(i pi (1 - t + 0.5)) + cos(i pi (1 + t - 0.5))$]
#definition(title:[1D-Wellengleichung als Anfangsrandwertproblem])[$ cases(#colorize(accent_1.darken(30%), wave_def_inner), 
#colorize( accent_2.darken(30%), wave_def_begin_u),
#colorize(accent_2.darken(30%), wave_def_begin_ut),
#colorize(accent_3.darken(30%), wave_def_left),
#colorize(accent_4.darken(30%), wave_def_right)
) $]<awp_wave>
#let wave_loss_main = text(size:14pt)[$L(u_1^1,..., u_(N_x)^(N_t)) = 1/(N_t N_x) (#colorize(accent_1.darken(30%), [$L_"inner" $])  + #colorize(accent_2.darken(30%), [$L_t_1$])  + #colorize(accent_2.darken(30%), [$L_t_2 $])  + #colorize(accent_3.darken(30%), [$L_x_1$]) + #colorize(accent_4.darken(30%), [$L_x_N_x $]))$]
#let wave_loss_inner = text(size:14pt)[$limits(sum)_(n=2)^(N_t - 1) limits(sum)_(i=2)^(N_x - 1) ((u_i^(n + 1) - 2 u_i^n + u_i^(n - 1))/((1/(N_t))^2) - (u_(i + 1)^n - 2 u_i^n + u_(i - 1)^n)/((2/(N_x))^2))^2$]
#let wave_loss_t_1 = text(size:14pt)[$kappa ^2 limits(sum)_(i=1)^(N_x) (u(0, -1 + (i - 1/2) 2/N_x) + 1/(2 (1/N_t)) u_t (0, -1 + (i - 1/2) 2/N_x) - u_i^1)^2$]
#let wave_loss_t_2 = text(size:14pt)[$limits(sum)_(i=1)^(N_x) ((u_i^2 - u_i^1 - 1/N_t u_t (1/N_t, -1 + (i - 1/2) 2/N_x))/((1/(N_t))^2) - (u_(i + 1)^1 - 2 u_i^1 + u_(i - 1)^1)/((2/(N_x))^2))^2$]
#let wave_loss_x_1 = text(size:14pt)[$limits(sum)_(n=2)^(N_t - 1) ((u_1^(n + 1) - 2 u_1^n + u_1^(n - 1))/((1/N_t)^2) - (u_2^n - 2 u_1^n + "extrap"(u_1^n, u_0^n, u((n - 1/2) 1/N_t, -1)))/((2/N_x )^2))^2$]
#let wave_loss_x_N_x = text(size:14pt)[$limits(sum)_(n=2)^(N_t - 1) ((u_(N_x)^(n + 1) - 2 u_(N_x)^n + u_(N_x)^(n - 1))/((1/N_t)^2) - ("extrap"(u_(N_x - 1)^n, u_(N_x)^n, u((n - 1/2) 1/N_t, 1)) - 2 u_(N_x)^n + u_(N_x - 1)^n )/((2/N_x)^2))^2$]
#definition(title:[Loss Funktion zu #ref(<awp_wave>)])[$ &#wave_loss_main,\
&#colorize(accent_1.darken(30%),[$L_"inner" = #wave_loss_inner$]), \
&#colorize(accent_2.darken(30%),[$L_t_1 = #wave_loss_t_1$]),\
&#colorize(accent_2.darken(30%),[$L_t_2 = #wave_loss_t_2$]),\
&#colorize(accent_3.darken(30%),[$L_x_1 = #wave_loss_x_1$]),\
&#colorize(accent_4.darken(30%),[$L_x_N_x = #wave_loss_x_N_x$])$]<wave_loss>
- $N_t$, $N_x$ Anzahl Gitterintervalle
- $kappa$ Stärke Einfluss Anfangswerte
- extrap nimmt Parabel an 0, 1 und 1.5, liefert Wert an 2 
    - $f(2) = (f(0) - 6 f(1) + 8 f(1.5))/3$.\
- Merke:
    - Jeder Summand $>= 0$
    - Jeder Summand entspricht Diskretisierung einer Bedingung
    - Diskretisierung erfüllt  $=>$ Summe = 0 
    - $L(u_1^1,..., u_(N_x)^(N_t)) = 0$, wenn alle Diskretisierungen erfüllt
    - Wichtig: Nicht genau Finite Differenzen Diskretisierung, da $L_t_1$ Gitterknoten auf Gitterzellen interpoliert
    
- Finite Differenzen Methode@s6nistam_s6nistamseminar_odil_2025  zum Vergleich
- Für verschiedene Gittergrößen und CFL-Zahlen ausführen
==== Experiment 1: ODIL mit Gauß-Newton-Verfahren
- $N_t, N_x in {16, 32, 64, 256}$
- $N_t <= N_x (=> "CFL" >= 1/2)$
- Optimierer Gauß-Newton 10 Iterationen ($=>$ kein mODIL)
- verschiedene Startlösungen
    - $u_0 = 0$
    - $u_0 = u_"FD"$
    - $u_0 tilde cal(N)(0,1)$
    - $u_0 tilde cal(U)(-1,1)$
==== Experiment 2: ODIL mit L-BFGS-B
- $N_t, N_x, u_0$ wie Experiment 1
- Optimierer L-BFGS-B (mit und ohne mODIL)
- 100 000 Iterationen
    - Vorzeitiger Abbruch falls $norm(gradient L(u_i)) <= 10^4 epsilon_M $

== Anwendung von ODIL auf nichtlineare PDGs
- Gauß-Newton LGS in einer Iteration exakt, wie verhält es sich im nichtlinearen Fall?
- 1D Burgers-Gleichung @dasari_numerical_2025
#let burgers_def_inner = [$(partial u)/(partial t) + u (partial u)/(partial x) = gamma (partial^2 u)/(partial x^2) " ," 0 <= x <= 1 ", " 0 <= t <= 10 " ," 0 < gamma$]
#let burgers_def_begin_u = [$u(0,x) = (2 gamma pi sin(pi x))/(a + cos(pi x))  " ," 0 < a$]
#let burgers_def_begin_ut = [$u_t (0,x) = -(2 gamma^2 pi^3 a sin(pi x))/((a + cos(pi x))^2)$]
#let burgers_def_left = [$u(t, 0) = 0$]
#let burgers_def_right = [$u(t,1) = 0$]
#definition(title: [1D Burgers-Gleichung als Anfangsrandwertproblem ])[$ cases(#colorize(accent_1.darken(30%), burgers_def_inner), 
#colorize( accent_2.darken(30%), burgers_def_begin_u),
#colorize(accent_2.darken(30%), burgers_def_begin_ut),
#colorize(accent_3.darken(30%), burgers_def_left),
#colorize(accent_4.darken(30%), burgers_def_right)
) $]<awp_burgers>
- $gamma$ Viskosität des Systems
- $a$ Parameter für die Form an $t = 0$
// #let burgers_loss_main = text(size:16pt)[$L(u_1^1,..., u_(N_x)^(N_t)) = 1/(N_t N_x) (#colorize(accent_1.darken(15%), [$L_"inner" $])  + #colorize(accent_2.darken(15%), [$L_t_1$]) + #colorize(accent_3.darken(15%), [$L_x_1$]) + #colorize(accent_4.darken(25%), [$L_x_N_x $]))$]
// #let burgers_loss_inner = text(size:16pt)[$sum_(n=1)^(N_t - 1) sum_(i=2)^(N_x - 1) (F D(u_i^(n + 1), u_i^n, u_(i + 1)^n, u_(i - 1)^n))^2$]
// #let burgers_loss_t_1 = text(size:16pt)[$kappa^2 sum_(i=1)^(N_x) (u(0, (i - 1/2) 1/N_x) + 1/(2 (10/N_t)) u_t (0, (i - 1/2) 1/N_x) - u_i^1)^2$]
// #let burgers_loss_x_1 = text(size:16pt)[$sum_(n=1)^(N_t - 1) (F D(u_1^(n + 1), u_1^n, u_2^n, "extrap"(u_1^n, u_0^n, u((n - 1/2) 10/N_t, -1))))^2$]
// #let burgers_loss_x_N_x = text(size:16pt)[$sum_(n=1)^(N_t - 1) (F D(u_(N_x)^(n + 1), u_(N_x)^n, "extrap"(u_(N_x - 1)^n, u_(N_x)^n, u((n - 1/2) 10/N_t, 1)), u_(N_x - 1)^n))^2$]
// #let burgers_loss_fd = text(size:16pt)[$F D(a,b,c,d) = (a - b )/(10/(N_t)) + b (c - d)/(2 1/N_x) - (c - 2 b + d)/((1/(N_x))^2) $]
// #definition(title:[Loss Funktion zu #ref(<awp_burgers>)])[$ &#burgers_loss_main,\
// &#colorize( accent_1.darken(30%), [$L_"inner" = #burgers_loss_inner$]), \
// &#colorize( accent_2.darken(30%), [$L_t_1 = #burgers_loss_t_1$]),\
// &#colorize( accent_3.darken(30%),[$L_x_1 = #burgers_loss_x_1$]),\
// &#colorize( accent_4.darken(30%),[$L_x_N_x = #burgers_loss_x_N_x$])\
// &#burgers_loss_fd$]
// - $kappa, N_t, N_x, "extrap"$ wie in #ref(<wave_loss>)
- Implementierung Finite Differenzen für Burgers-Gleichung sprengt Rahmen
- Stattdessen: $"CFL" <= (100 gamma N_x)/(abs(a - 1) N_t)$
- 2 Experimente
    - Test der CFL-Bedingung analog zu Experimenten 1 und 2
    - Test der numerischen Stabilität bei Variation von $gamma$ und $a$
==== Experiment 3: CFL-Bedingung der Burgers-Gleichung in ODIL
- $N_t, N_x, u_0$ wie Experiment 1 und 2
- Optimierer Gauß-Newton und L-BFGS-B
    - Gauß-Newton Parameter wie Experiment 1
    - L-BFGS-B Parameter wie Experiment 2
- $gamma = 0.02, a = 2 => "CFL" <= (2 N_x)/N_t $
#pagebreak()
==== Experiment 4: Numerische Stabilität von ODIL auf der Burgers-Gleichung bei Variation von $gamma$ und $a$
- $gamma in {1/100, 2/100, 4/100, 8/100, 16/100}, a in {2, 3, 5, 9, 17} => gamma_i / (alpha_j - 1) = 2^(i - j)/100, i ,j in {0,...,4}$
- $N_t = 512, N_x = 64$
- $"CFL" <= 2^(i - j) 1/8, i, j in {0, ..., 4}$
- Optimierer Gauß-Newton und L-BFGS-B
    - Gauß-Newton Parameter wie Experiment 1
    - L-BFGS-B Parameter wie Experiment 2
= Ergebnisse
== Vergleich zwischen ODIL und Finite Differenzen
#subfigure(
    figure(crop(image("/img/Experiment 1/256 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 256, N_x = 256,\ "CFL" = 0.5$]),<wave_newton_256_256>, 
    figure(crop(image("/img/Experiment 1/64 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 256,\ "CFL" = 2$]),<wave_newton_64_256>,
    figure(crop(image("/img/Experiment 1/16 64.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 64,\ "CFL" = 2$]),<wave_newton_16_64>, 
    caption:[ODIL mit Gauß-Newton-Verfahren und verschiedenen Gittern],
    columns: (1fr, 1fr, 1fr),
    // sub-delay: 12
)
#pagebreak()
// #let newton_odil_results = csv("./data/Experiment 1.txt", delimiter: " ")
// #let newton_odil_results_sci = convert-csv-to-sci(newton_odil_results)
// #set-num(digits: 2)
// #set-round(mode: "places", precision: 2)
// #table5col(..newton_odil_results_sci.flatten())
- 3 Fälle zu erkennen:
    - Konvergenz zur exakten Lösung der Normalengleichung
        - $"CFL" <= 1$
        -  $kappa_2 (J^T J) < 10^20$
    - Konvergenz zu lokalem Minimum
        - $"CFL" >= 1$
        -  $kappa_2 (J^T J) > 10^20$
    - Divergenz
        - $"CFL" >= 1$
        -  $kappa_2 (J^T J) > 10^20$
- Ob Fall 2 oder 3 hängt stark von $u_0$ ab
    - Für $u_0 = 0$ Konvergenz häufig, da 0 triviale Lösung der 1D Wellengleichung
- Manchmal ODIL besser, manchmal Finite Differenzen besser
- Gauß-Newton bei exakter Rechnung in einem Schritt exakt, bei ODIL allerdings inexakt und schlechte Kondition
- BFGS-Verfahren löst lineare Probleme nicht exakt
    - springt nicht direkt in Nähe der exakten Lösung der Normalengleichung, welche durch Kondition stark fehlerbehaftet ist
    - nähert sich mit Liniensuche in kleinen Schritten guter Lösung
// #let bfgs_odil_results = csv("./data/Experiment 2.txt", delimiter: " ")
// #let bfgs_odil_results_sci = convert-csv-to-sci(bfgs_odil_results)
// #set-num(digits: 2)
// #set-round(mode: "places", precision: 2)
// #subfigure(
//     figure(crop(image("/img/Experiment 2/16 16.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 16$]),<wave_bfgs_16_16>, 
//     figure(crop(image("/img/Experiment 2/16 32.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 32$]),<wave_bfgs_16_32>, 
//     figure(crop(image("/img/Experiment 2/32 32.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 32$]),<wave_bfgs_32_32>, 
//     figure(crop(image("/img/Experiment 2/16 64.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 64$]),<wave_bfgs_16_64>, 
//     figure(crop(image("/img/Experiment 2/32 64.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 64$]),<wave_bfgs_32_64>, 
//     figure(crop(image("/img/Experiment 2/64 64.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 64$]),<wave_bfgs_64_64>, 
//     caption:[ODIL mit L-BFGS-B und verschiedenen Gittern (1/3)],
//     columns: (1fr, 1fr, 1fr)
// )
// #subfigure(
//     figure(crop(image("/img/Experiment 2/16 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 128$]),<wave_bfgs_16_128>, 
//     figure(crop(image("/img/Experiment 2/32 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 128$]),<wave_bfgs_32_128>, 
//     figure(crop(image("/img/Experiment 2/64 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 128$]),<wave_bfgs_64_128>, 
//     figure(crop(image("/img/Experiment 2/128 128.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 128, N_x = 128$]),<wave_bfgs_128_128>, 
//     figure(crop(image("/img/Experiment 2/16 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 256$]),<wave_bfgs_16_256>, 
//     figure(crop(image("/img/Experiment 2/32 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 32, N_x = 256$]),<wave_bfgs_32_256>, 
//     caption:[ODIL mit L-BFGS-B und verschiedenen Gittern (2/3)],
//     columns: (1fr, 1fr, 1fr),
//     sub-delay: 6
// )
#subfigure(
    figure(crop(image("/img/Experiment 2/64 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 256$]),<wave_bfgs_64_256>, 
    figure(crop(image("/img/Experiment 2/128 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 128, N_x = 256$]),<wave_bfgs_128_256>, 
    figure(crop(image("/img/Experiment 2/256 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 256, N_x = 256$]),<wave_bfgs_256_256>, 
    // caption:[ODIL mit L-BFGS-B und verschiedenen Gittern (3/3)],
    caption:[ODIL mit L-BFGS-B und verschiedenen Gittern],
    columns: (1fr, 1fr, 1fr),
    // sub-delay: 12
)
#pagebreak()
// #table4col(..bfgs_odil_results_sci.flatten())
- L-BFGS-B liefert für genügend großes Gitter und Startlösung $u = 0$ immer gute Ergebnisse und ist in der Lage CFL-Bedingung zu ignorieren
- Je größer das Gitter und die CFL-Zahl, umso mehr Iterationen notwendig
- Startlösung hat großen Einfluss auf die Anzahl der benötigten Iterationen
    - Zufällige Startlösung führt zu großem Rauschen, welches nur langsam verschwindet
    - Exakte Lösung oder FD Lösung welche CFL-Bedingung erfüllt führt zu starker Beschleunigung
    - FD Lösung, welche die CFL-Bedingung nicht erfüllt, kann zu schlechter Lösung führen, welche lokales Minimum der Loss-Funktion ist
- Zu viele Iterationen können zu verlassen der Lösung und finden einer schlechteren Lösung (mit geringerem Loss) führen
- Multigrid sorgt nicht für Unterschiede in Genauigkeit oder Erscheinungsbild der Lösung, aber beschleunigt Konvergenz
#pagebreak()
== Anwendung von ODIL auf nichtlineare PDGs
- ODIL mit Gauß-Newton-Verfahren auf Burgers-Gleichung stark anfällig für CFL-Bedingung
- CFL-Zahl musste extrem klein gewählt werden, um überhaupt Konvergenz zu erzielen
#subfigure(
    figure(crop(image("/img/Experiment 3/128 16.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 128, N_x = 16$]),<burgers_newton_128_16>, 
    figure(crop(image("/img/Experiment 3/256 16.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 256, N_x = 16$]),<burgers_newton_256_16>, 
    figure(crop(image("/img/Experiment 3/256 32.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 256, N_x = 32$]),<burgers_newton_256_32>,
    caption:[ODIL mit Gauß-Newton-Verfahren auf der Burgers-Gleichung],
    columns: (1fr, 1fr, 1fr),
    label: <burgers_newton>
)\
- L-BFGS-B liefert wie bei Experiment 2 mit $u_0 = 0$ auf jeder getesteten Gittergröße ein sehr gutes Ergebnis, braucht aber sehr lange zur Konvergenz
#subfigure(
    figure(crop(image("/img/Experiment 3/16 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 16, N_x = 256$]),<burgers_bfgs_16_256>, 
    figure(crop(image("/img/Experiment 3/64 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 64, N_x = 256$]),<burgers_bfgs_64_256>,
    figure(crop(image("/img/Experiment 3/256 256.svg"), trim: (top: -14%, bottom: -13%, left: -15%, right: -11%)), caption: [$N_t = 256, N_x = 256$]),<burgers_bfgs_256_256>,
    caption:[ODIL mit Gauß-Newton-Verfahren auf der Burgers-Gleichung],
    columns: (1fr, 1fr, 1fr),
    label: <burgers_bfgs>
)
- Ergebnisse von Experiment 4 genau wie Experiment 3 
    - Mit dem Gauß-Newton-Verfahren weiterhin sehr empfindlich gegenüber CFL-Bedingung
    - L-BFGS-B weiterhin mit Startlösung $u_0 = 0$ unabhängig von Wahl der Parameter gute Ergebnisse
- Je größer $gamma$ bzw. je kleiner $a$, umso mehr Iterationen nötig
- Impliziert, dass CFL-Zahl direkten Einfluss auf die benötigte Iterationen hat
= Diskussion
== Bewertung der Ergebnisse
- ODIL kann CFL-Bedingung umgehen
- Funktioniert für das Gauß-Newton-Verfahren nur eingeschränkt 
- L-BFGS-B mit $u_0 = 0$ sehr gutes Werkzeug, vor allem mit Multigrid 
- Aufstellen einer geeigneten Abbruchbedingung könnte hilfreich sein
== Ausblick
- Experimente auf 1D Shallow Water Equations
- ODIL Fähigkeiten für inverse Probleme und fehlende Anfangs- bzw Randwerte
- ODIL in Julia implementieren
- Gewichtete Summen in Loss-Funktion
#pagebreak()
== Kritikpunkte
- ODIL nur auf expliziten Diskretisierungen betrachtet, da CFL-Bedingung nur dort relevant 
- Durch ODIL entsteht mehr Rechenaufwand
- Lohnt es sich, ODIL auf einer expliziten Diskretisierung zu verwenden, anstatt eine implizite Diskretisierung zu verwenden?
- Wie verhalten sich normale implizite Verfahren im Vergleich zu implizitem ODIL?
#pagebreak()
#show bibliography: set heading(outlined: false)
#bibliography("Seminar ODIL.bib")