/* [Beschriftung] */
beschriftung = "edi"; // z.B. Karotten, Minze; leer = Blanko
schrift = "Liberation Sans:style=Bold";
text_breite_max = 44;
// Kurze Namen bleiben kleiner; lange Namen werden auf die Breite skaliert.
breite_pro_zeichen = 6;

/* [Abmessungen] */
schild_breite = 52;
schild_hoehe = 30;
gesamtlaenge = 110;
eckenradius = 7;
stiel_breite = 12;
spitzenlaenge = 30;
uebergang_radius = 10;
grund_dicke = 1.6;
erhoehung = 0.4; // Rand UND Text: Oberkante bei 2 mm
rand_breite = 1;
rand_abstand = 1;

/* [Hidden] */
$fn = 80;
schild_unten = gesamtlaenge - schild_hoehe;
hals_unten = schild_unten - uebergang_radius;

module schild_2d() {
    translate([0, schild_unten + schild_hoehe/2])
        offset(r=eckenradius)
            square([schild_breite-2*eckenradius,
                    schild_hoehe-2*eckenradius], center=true);
}

module kontur_2d() {
    union() {
        schild_2d();
        // Erdspieß mit leicht stumpfer Spitze.
        polygon([[-0.4,0], [0.4,0],
                 [stiel_breite/2,spitzenlaenge],
                 [stiel_breite/2,hals_unten+0.01],
                 [-stiel_breite/2,hals_unten+0.01],
                 [-stiel_breite/2,spitzenlaenge]]);
        // Konkave Rundungen zwischen Stiel und Schild.
        difference() {
            translate([-stiel_breite/2-uebergang_radius,hals_unten])
                square([stiel_breite+2*uebergang_radius,
                        uebergang_radius+eckenradius]);
            for (seite=[-1,1])
                translate([seite*(stiel_breite/2+uebergang_radius),hals_unten])
                    circle(r=uebergang_radius);
        }
    }
}

module rand_flaeche(einzug, unten) {
    intersection() {
        offset(delta=-einzug) kontur_2d();
        translate([-schild_breite,unten])
            square([2*schild_breite,gesamtlaenge]);
    }
}

union() {
    linear_extrude(height=grund_dicke) kontur_2d();
    translate([0,0,grund_dicke])
        linear_extrude(height=erhoehung)
            difference() {
                rand_flaeche(rand_abstand, schild_unten-6);
                rand_flaeche(rand_abstand+rand_breite,
                            schild_unten-6+rand_breite);
            }
    if (beschriftung != "")
        translate([0,schild_unten+ schild_hoehe/2,grund_dicke])
            linear_extrude(height=erhoehung)
                // Exakte Zielbreite, Seitenverhältnis bleibt erhalten.
                resize([min(text_breite_max,
                            schild_breite-2*(rand_abstand+rand_breite+2),
                            len(beschriftung)*breite_pro_zeichen),0], auto=true)
                    text(beschriftung, size=10, font=schrift,
                         halign="center", valign="center");
}
