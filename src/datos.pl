:- module(datos, [criatura/6, jardin/6, orden_criaturas/1,
                  jardines/1, regla/2, incompatibles/2, alimento_dieta/2,
                  desafio/2, requisito_desafio/2]).

% criatura(Nombre, Habitat, Dieta, Actividad, Tamano, Temperamento).
criatura(ajolote, agua, carnivora, nocturna, pequena, pacifica).
criatura(garza, agua, carnivora, diurna, grande, pacifica).
criatura(ciervo, bosque, herbivora, diurna, grande, pacifica).
criatura(zorro, bosque, omnivora, nocturna, mediana, territorial).
criatura(gecko, roca, carnivora, nocturna, pequena, pacifica).
criatura(tortuga, roca, herbivora, nocturna, mediana, territorial).
criatura(conejo, pradera, herbivora, diurna, mediana, pacifica).
criatura(erizo, pradera, omnivora, nocturna, pequena, territorial).

% El alimento requerido se deriva de la dieta para evitar datos duplicados.
alimento_dieta(herbivora, hojas).
alimento_dieta(carnivora, insectos).
alimento_dieta(omnivora, fruta).

% jardin(Nombre, Habitats, Alimentos, Iluminacion, Refugio, Capacidad).
jardin(laguna, [agua], [insectos, fruta], si, no, 4).
jardin(bosque, [bosque, agua], [hojas, fruta, insectos], si, si, 5).
jardin(terrario_rocoso, [roca], [hojas, insectos], no, si, 3).
jardin(pradera, [pradera], [hojas, fruta, insectos], si, si, 4).

orden_criaturas([ajolote, garza, ciervo, zorro, gecko, tortuga, conejo, erizo]).
jardines([laguna, bosque, terrario_rocoso, pradera]).

% Pares incompatibles declarados una sola vez; incompatibles/2 es simetrico.
incompatibles(ajolote, garza).

% Desafio MVP: lograr que la garza habite la laguna.
desafio(primera_visita, 'Aloja la garza en la laguna y completa una distribucion valida.').
requisito_desafio(primera_visita, ubicacion(garza, laguna)).

regla(1, 'Cada criatura debe aparecer exactamente una vez en una distribucion completa.').
regla(2, 'Toda asignacion debe referirse a una criatura y un jardin existentes.').
regla(3, 'El jardin debe ofrecer el habitat requerido por la criatura.').
regla(4, 'El jardin debe ofrecer el alimento que corresponde a la dieta de la criatura.').
regla(5, 'Toda criatura nocturna necesita un jardin con refugio.').
regla(6, 'Toda criatura diurna necesita un jardin con iluminacion.').
regla(7, 'Una criatura grande ocupa dos unidades; las demas ocupan una.').
regla(8, 'La suma del espacio ocupado no puede superar la capacidad del jardin.').
regla(9, 'Las parejas declaradas incompatibles no pueden compartir jardin.').
regla(10, 'Dos criaturas territoriales no pueden compartir jardin.').
regla(11, 'Cada desafio puede exigir ubicaciones concretas adicionales.').
