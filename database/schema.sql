SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

CREATE DATABASE IF NOT EXISTS humedales_vivos CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE humedales_vivos;

-- ================================================
-- TABLES
-- ================================================

CREATE TABLE `user` (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100)  NOT NULL,
    email         VARCHAR(150)  NOT NULL UNIQUE,
    password_hash VARCHAR(255)  NOT NULL,
    role          ENUM('user', 'admin') DEFAULT 'user',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE wetland (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(150) NOT NULL,
    status       ENUM('good', 'threatened', 'critical') NOT NULL,
    area_ha      VARCHAR(20),
    latitude     DECIMAL(10,7) NOT NULL,
    longitude    DECIMAL(10,7) NOT NULL,
    district     VARCHAR(100),
    wetland_type VARCHAR(50) DEFAULT 'Lagunar',
    description  TEXT,
    full_description TEXT,
    biodiversity TEXT,
    threats      TEXT,
    image_url    VARCHAR(500),
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE species (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    common_name         VARCHAR(150) NOT NULL,
    scientific_name     VARCHAR(200),
    type                ENUM('fauna', 'flora') NOT NULL,
    conservation_status VARCHAR(100),
    description         TEXT,
    image_url           VARCHAR(500),
    is_endangered       BOOLEAN DEFAULT FALSE
);

-- N:M wetland <-> species
CREATE TABLE wetland_species (
    wetland_id INT NOT NULL,
    species_id INT NOT NULL,
    PRIMARY KEY (wetland_id, species_id),
    FOREIGN KEY (wetland_id) REFERENCES wetland(id) ON DELETE CASCADE,
    FOREIGN KEY (species_id) REFERENCES species(id)  ON DELETE CASCADE
);

CREATE TABLE report (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    user_id        INT,
    wetland_id     INT NOT NULL,
    threat_type    VARCHAR(100) NOT NULL,
    description    TEXT NOT NULL,
    contact_name   VARCHAR(100) NOT NULL,
    contact_email  VARCHAR(150) NOT NULL,
    contact_phone  VARCHAR(30),
    tracking_number VARCHAR(20) NOT NULL UNIQUE,
    status         ENUM('pending', 'reviewing', 'resolved') DEFAULT 'pending',
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)    REFERENCES `user`(id)   ON DELETE SET NULL,
    FOREIGN KEY (wetland_id) REFERENCES wetland(id)  ON DELETE RESTRICT
);

-- ================================================
-- WETLAND DATA
-- ================================================

INSERT INTO wetland (name, status, area_ha, latitude, longitude, district, wetland_type, description, full_description, biodiversity, threats, image_url) VALUES

('Torca y Guaymaral', 'good', '43.3 ha', 4.7921, -74.0396, 'Usaquen/Suba', 'Lagunar',
 'Complejo de dos cuerpos de agua en el norte de Bogotá. Alberga más de 150 especies de aves y sirve como parada clave en rutas migratorias continentales.',
 'El complejo Torca-Guaymaral, con 43.3 hectáreas, está conformado por dos cuerpos de agua que funcionan como unidad ecológica. Es uno de los humedales más accesibles para la educación ambiental de la ciudad. Alberga colonias de garzas, patos migratorios provenientes de Norteamérica y la emblemática Tingua Bogotana. Regula inundaciones del río Bogotá en temporadas de lluvia y recarga acuíferos subterráneos de la sabana. Fue declarado Parque Ecológico Distrital de Manejo Especial en 1994.',
 'Tingua Bogotana, patos migratorios, garza real, cormorán neotropical, martín pescador, colibrí chillón, junco, totora',
 'Expansión urbana del norte de Bogotá, vertimientos de aguas grises domésticas, sedimentación por construcciones cercanas',
 'assets/torca_y_guaymaral.webp'),

('La Conejera', 'good', '58.9 ha', 4.7619, -74.1038, 'Suba', 'Lagunar',
 'Humedal con mayor biodiversidad de Bogotá. Último refugio viable de la Tingua Bogotana en la sabana y reserva de flora nativa única.',
 'La Conejera, con 58.9 hectáreas, registra más de 180 especies de plantas vasculares y es el único humedal bogotano con poblaciones reproductoras estables de Tingua Bogotana. Su corredor de bosque nativo conecta con los cerros occidentales. Fue declarado Reserva Natural por la CAR Cundinamarca. Cuenta con un sendero de interpretación ambiental administrado por la comunidad organizada del sector.',
 'Tingua Bogotana, Pato Turrio, Zambullidor Andino, garza blanca, garza tricolor, junco, totora, helecho acuático',
 'Presión inmobiliaria en su borde sur, lixiviados históricos del relleno sanitario Doña Juana, sedimentación por escorrentía',
 'assets/la_conejera.webp'),

('Córdoba', 'good', '40.5 ha', 4.7041, -74.0660, 'Suba', 'Lagunar',
 'Destacado por su bosque nativo bien conservado y la activa participación de voluntarios comunitarios en su protección.',
 'El humedal Córdoba, con 40.5 hectáreas, es uno de los pocos humedales bogotanos con franja de bosque nativo en buen estado. Gracias al trabajo sostenido de colectivos ciudadanos, ha recuperado cobertura vegetal y calidad de agua en los últimos 20 años. Alberga el festival anual de avistamiento de aves más concurrido de la ciudad. Está conectado hidrológicamente con Juan Amarillo, conformando un corredor ecológico de gran valor.',
 'Tingua Bogotana, pato careto, garza del ganado, libélulas, ranas, junco, totora, sombrilla de pantano',
 'Crecimiento urbano en su periferia, acumulación de residuos sólidos, sedimentación por obras de infraestructura',
 'assets/cordoba.webp'),

('Juan Amarillo (Tibabuyes)', 'threatened', '222.5 ha', 4.7203, -74.0981, 'Suba/Engativa', 'Lagunar',
 'El humedal más extenso de Bogotá con 222.5 hectáreas. Regulador hídrico vital del occidente capitalino, amenazado por vertimientos ilegales.',
 'Juan Amarillo o Tibabuyes es el humedal de mayor extensión del Distrito Capital, abarcando territorios de Suba y Engativá. Históricamente fue un lago de la sabana que se fue reduciendo por drenaje para cultivos y urbanización. Hoy recibe aguas del canal Córdoba y el canal Salitre. Ha sido escenario de proyectos de restauración del Jardín Botánico y la Secretaría de Ambiente. Su gran extensión lo convierte en refugio de peces nativos como la capitaneja y el chucua.',
 'Pato canadiense, garza real, tingua bogotana, tingua moteada, peces nativos capitaneja, totora, junco, barbasco',
 'Vertimientos industriales y domésticos sin tratar, invasión de la ronda hídrica, sedimentación acelerada',
 'assets/juan_amarillo.webp'),

('Jaboque', 'critical', '148 ha', 4.7247, -74.1436, 'Engativa', 'Lagunar',
 'Humedal de gran importancia arqueológica muisca. Enfrenta una severa crisis de contaminación que amenaza su biodiversidad acuática.',
 'Jaboque, con 148 hectáreas, es el segundo humedal más grande de Bogotá. Tiene un valor cultural excepcional: en su ronda se encontraron monolitos y ofrendas del pueblo Muisca, quienes lo consideraban sagrado. Actualmente recibe aguas residuales del canal Jaboque con alta carga orgánica. A pesar de esto, mantiene colonias de aves resistentes y parches de vegetación acuática. La administración distrital ha adelantado obras de saneamiento con avances lentos.',
 'Gavilán maromero, pato turrio, tingua bogotana, ranas, peces resistentes, totora, sombrilla de pantano',
 'Vertimientos de aguas residuales sin tratamiento, invasión de la ronda, reducción del espejo de agua por sedimentación',
 'assets/jaboque.webp'),

('Santa María del Lago', 'good', '10.8 ha', 4.6949, -74.0941, 'Engativa', 'Lagunar',
 'Ejemplo exitoso de recuperación ambiental urbana. Sirve como aula viva para la educación ambiental de colegios y universidades bogotanas.',
 'Santa María del Lago, con 10.8 hectáreas, pasó de ser un basurero improvisado a un espacio de naturaleza en plena ciudad gracias a procesos de restauración iniciados en los años noventa. Cuenta con senderos peatonales perimetrales y es visitado diariamente por ciudadanos del sector de Normandía. Su recuperación inspiró procesos similares en otros humedales de la ciudad. El espejo de agua permite observar patos y garzas a pocos metros de distancia.',
 'Pato turrio, pato canadiense, garza real, tingua bogotana, garza del ganado, junco, totora, helecho acuático',
 'Sedimentación por escorrentía de vías pavimentadas, basuras arrojadas por transeúntes, eutrofización por exceso de nutrientes',
 'assets/santa_maria_del_lago.webp'),

('El Salitre', 'good', '20.1 ha', 4.6674, -74.0878, 'Barrios Unidos', 'Lagunar',
 'Humedal estratégico del centro de Bogotá. Recuperado mediante restauración ecológica y articulado con ciclovías y parques lineales.',
 'El humedal El Salitre, con 20.1 hectáreas, fue uno de los primeros en recibir un plan de manejo ambiental en Bogotá. Su restauración incluyó reintroducción de vegetación nativa y barreras contra la invasión urbana. Hoy articula un corredor verde con el parque El Salitre y el Jardín Botánico. La presencia de cormoranes y garzas en pleno centro de la ciudad lo convierte en referente de la conexión entre biodiversidad y urbanismo.',
 'Garza real, pato careto, tingua bogotana, cormorán neotropical, chamón, junco, totora, cola de zorro acuática',
 'Contaminación por escorrentía de avenidas principales, presión de densificación inmobiliaria, invasión de plantas exóticas',
 'assets/el_salitre.webp'),

('Capellanía', 'threatened', '13.6 ha', 4.6749, -74.1307, 'Fontibon', 'Lagunar',
 'Humedal en proceso de recuperación activa en Fontibón. Importante corredor para aves migratorias entre el occidente de Bogotá y los cerros.',
 'Capellanía, con 13.6 hectáreas, se encuentra en Fontibón, cerca al aeropuerto El Dorado. A pesar de su pequeña extensión, cumple una función crucial como corredor de paso para aves migratorias que viajan entre los Andes y la Amazonia. Ha sido objeto de proyectos de restauración financiados por el Fondo de Adaptación y la Secretaría de Ambiente. Las comunidades del sector participan activamente en brigadas de limpieza y monitoreo de aves.',
 'Patos migratorios, garza del ganado, tingua bogotana, bisbita de campo, junco, totora, cortadera',
 'Fragmentación por infraestructura vial, contaminación acústica del aeropuerto, invasión de especies exóticas',
 'assets/capellania.webp'),

('Meandro del Say', 'critical', '41.8 ha', 4.6769, -74.1644, 'Fontibon/Funza', 'Lagunar',
 'Complejo humedal-bosque en estado crítico entre Fontibón y Funza. Alta contaminación por vertimientos industriales del occidente bogotano.',
 'Meandro del Say, con 41.8 hectáreas, corresponde a un antiguo meandro del río Bogotá aislado por obras de rectificación. Tiene jurisdicción compartida entre el Distrito Capital y el municipio de Funza, lo que ha dificultado su gestión integral. Aún conserva parches de vegetación emergente y es refugio de algunas especies de aves y anfibios resistentes. Requiere intervención urgente y coordinada entre el Distrito y la CAR Cundinamarca.',
 'Pato turrio, garza del ganado, tingua bogotana, ranas resistentes, totora, junco en parches aislados',
 'Vertimientos industriales del corredor vial Madrid-Mosquera, invasión urbana ilegal, ausencia de manejo coordinado entre municipios',
 'assets/meandro_del_say.webp'),

('Hyntiba - El Escritorio', 'good', '9.2 ha', 4.7026, -74.1699, 'Fontibon', 'Lagunar',
 'Pequeño humedal en Fontibón de gran valor como refugio para aves especializadas en ambientes acuáticos someros.',
 'Hyntiba, con 9.2 hectáreas, es uno de los humedales menos conocidos de Bogotá pero ecológicamente relevante. Su nombre proviene del muisca y significa "lugar de agua limpia". El espejo de agua somero lo convierte en hábitat ideal para aves que se alimentan en aguas poco profundas. La Secretaría de Ambiente realizó un plan de manejo en 2018. La comunidad local ha conformado un comité de vigilancia ciudadana para su protección.',
 'Tingua bogotana, playero occidental, garza del ganado, insectos acuáticos, junco, totora, lenteja de agua',
 'Presión agrícola y floricultura en su periferia, sedimentación por escorrentías, riesgo de desecación en temporadas secas',
 'assets/hyntiba.webp'),

('El Burro', 'critical', '18.8 ha', 4.6440, -74.1505, 'Kennedy', 'Lagunar',
 'Humedal fragmentado en Kennedy que ha perdido más del 70% de su área original. En proceso crítico de restauración ecológica participativa.',
 'El Burro, con 18.8 hectáreas, es uno de los humedales más afectados por la urbanización acelerada de Kennedy. En los años setenta cubría más de 60 hectáreas. Su fragmentación en varios cuerpos de agua aislados dificulta el mantenimiento de sus funciones ecológicas. Un proceso de restauración liderado por la comunidad, junto con el Jardín Botánico, ha logrado recuperar parches de vegetación nativa. Es el humedal bogotano con mayor número de jornadas de limpieza ciudadana por año.',
 'Tingua bogotana, pato turrio, garza real, chucha, insectos acuáticos, junco, totora en recuperación',
 'Fragmentación severa por vías y urbanizaciones, vertimientos domésticos, acumulación de escombros, vandalismo',
 'assets/el_burro.webp'),

('La Vaca', 'critical', '16.5 ha', 4.6271, -74.1593, 'Kennedy', 'Lagunar',
 'Humedal en estado crítico en Kennedy. Altamente fragmentado por invasiones urbanas y contaminado por aguas residuales sin tratar.',
 'La Vaca, con 16.5 hectáreas, enfrenta una de las crisis ambientales más agudas de Bogotá. Está dividido en dos fragmentos —La Vaca Norte y La Vaca Sur— separados por la avenida Ciudad de Cali. Recibe vertimientos de aguas residuales con altos niveles de demanda biológica de oxígeno. A pesar del deterioro, mantiene colonias de aves resistentes. La Secretaría de Ambiente tiene proyectada su restauración integral como área prioritaria.',
 'Pato turrio resistente, garza del ganado, tingua bogotana, invertebrados tolerantes a contaminación, escasos parches de totora',
 'Contaminación severa por aguas residuales, fragmentación por infraestructura vial, invasión urbana de la ronda',
 'assets/la_vaca.webp'),

('Techo', 'threatened', '11.4 ha', 4.6446, -74.1408, 'Kennedy', 'Lagunar',
 'Humedal en consolidación ambiental en Kennedy. Actúa como corredor biológico entre el sur y el occidente de la ciudad.',
 'El humedal Techo, con 11.4 hectáreas, se ubica entre Kennedy Central y Tintal. Pese a ser uno de los más pequeños, cumple una función estratégica como corredor biológico. Ha sido objeto de múltiples intervenciones de restauración por parte de la Secretaría de Ambiente y el Acueducto de Bogotá. Cuenta con cerramiento perimetral y señalética educativa. Los corredores de joven vegetación nativa están atrayendo progresivamente nuevas especies de aves.',
 'Pato careto, garza del ganado, tingua bogotana, libélulas, insectos acuáticos, junco en recuperación, totora joven',
 'Presión urbanística de proyectos de vivienda, contaminación de canales afluentes, invasión de plantas exóticas',
 'assets/techo.webp'),

('Tingua Azul', 'critical', '53.0 ha', 4.6062, -74.1584, 'Kennedy/Bosa', 'Lagunar',
 'Importante humedal del sur de Bogotá incluido en programas prioritarios de restauración del Distrito por su estado crítico.',
 'Tingua Azul, con 53 hectáreas, es el humedal más extenso del sur de Bogotá. Fue incluido en el Plan de Gestión Ambiental del Distrito como área de intervención prioritaria. A pesar del deterioro, conserva la mayor extensión de totoral del sur capitalino, que sirve de refugio y sitio de anidación para la tingua bogotana. Organizaciones ambientales locales realizan monitoreos mensuales de avifauna.',
 'Tingua bogotana, pato turrio, garza real, garza del ganado, invertebrados acuáticos, mayor totoral del sur bogotano, junco',
 'Contaminación severa por canales Castilla y afluentes, fragmentación por avenidas, disposición clandestina de escombros',
 'assets/tingua_azul.webp'),

('Tibanica', 'critical', '51.0 ha', 4.6026, -74.2044, 'Bosa/Soacha', 'Lagunar',
 'Extenso complejo humedal-bosque en Bosa y Soacha. Enfrenta una crisis ambiental crítica por contaminación industrial transfronteriza.',
 'Tibanica, con 51 hectáreas, es el humedal más austral de Bogotá y comparte jurisdicción con el municipio de Soacha. Su nombre proviene del muisca y significa "borde del agua". Registra más de 80 especies de aves documentadas. Enfrenta una crisis severa por vertimientos de la zona industrial de Cazucá que generan altas concentraciones de metales pesados. El Instituto Humboldt ha realizado estudios de biodiversidad en su área.',
 'Pato careto, garza real, tingua bogotana, tingua moteada, chamón, gavilán maromero, totora, junco, vegetación de transición',
 'Contaminación industrial de Cazucá, vertimientos domésticos sin tratar, fragmentación por límite municipal',
 'assets/tibanica.webp'),

('La Isla', 'threatened', '21.8 ha', 4.6184, -74.2131, 'Bosa', 'Lagunar',
 'Humedal en recuperación activa en Bosa. Importante refugio de biodiversidad en la zona sur de Bogotá y corredor con la cuenca del río Bogotá.',
 'La Isla, con 21.8 hectáreas, recibe su nombre por encontrarse rodeada de canales y vías que la aislan en el tejido urbano de Bosa. Su posición la convierte en corredor entre los humedales del sur y el río Bogotá. Registra la presencia de anfibios nativos como ranas y sapos que han desaparecido de otros humedales capitalinos. La comunidad gestiona un proyecto de educación ambiental escolar vinculado al humedal.',
 'Pato turrio, garza real, tingua bogotana, ranas nativas, sapos, invertebrados bentónicos, totora, junco, vegetación riparia',
 'Presión urbana de proyectos VIS en el entorno, contaminación por escorrentía, invasión de la ronda por cultivos ilegales',
 'assets/la_isla.webp'),

('Tunjo - La Libélula', 'critical', '44.0 ha', 4.5758, -74.1424, 'Tunjuelito/Ciudad Bolívar', 'Lagunar',
 'Humedal crítico en el sur de Bogotá con altos niveles de contaminación. Recibe aguas de zonas industriales del Tunjuelo y Ciudad Bolívar.',
 'Tunjo - La Libélula, con 44 hectáreas, es un sistema de humedales interconectados en Tunjuelito y Ciudad Bolívar. El nombre Tunjo hace referencia a las figuras de oro muisca encontradas en la zona. Recibe el impacto de industrias de cuero del río Tunjuelo, que aportan cromo y otros metales pesados. A pesar de la grave contaminación, la CAR registra más de 40 especies de aves. Requiere saneamiento hídrico urgente como condición previa a cualquier restauración.',
 'Pato turrio tolerante, garza del ganado, tingua bogotana, libélulas adaptadas, macroinvertebrados resistentes, parches de totora y junco',
 'Contaminación por metales pesados de industrias de curtiembre, vertimientos domésticos, disposición ilegal de residuos',
 'assets/tunjo.webp');

-- ================================================
-- SPECIES DATA
-- ================================================

INSERT INTO species (common_name, scientific_name, type, conservation_status, description, image_url, is_endangered) VALUES

('Tingua Bogotana', 'Rallus semiplumbeus', 'fauna', 'En Peligro Crítico (Endémica)',
 'Ave acuática endémica de la sabana de Bogotá, clasificada en Peligro Crítico por la UICN. Mide entre 23 y 28 cm. Su plumaje es gris pizarra con flancos barrados en blanco y negro. Se alimenta de insectos, crustáceos y pequeños peces que encuentra en los juncos. Construye su nido oculto entre la vegetación emergente. Su población se estima en menos de 1.000 individuos maduros. Es el ave símbolo de la conservación de los humedales bogotanos.',
 'assets/tingua_bogotana.webp', TRUE),

('Pato Turrio', 'Oxyura jamaicensis', 'fauna', 'Preocupación Menor',
 'Pato buceador de pequeño tamaño, también llamado pato volcanero. El macho en época reproductiva luce un llamativo pico celeste brillante, cola erecta y plumaje castaño rojizo. Se zambulle hasta 3 metros de profundidad para capturar insectos acuáticos, larvas y vegetación sumergida. En Colombia se encuentra desde los 2.000 hasta los 3.800 metros de altitud. Es un indicador de calidad del agua por su sensibilidad a la contaminación orgánica.',
 'assets/pato_turrio.webp', FALSE),

('Garza Real', 'Ardea cinerea', 'fauna', 'Preocupación Menor',
 'Gran garza de hasta 98 cm de longitud y 175 cm de envergadura alar. Su plumaje es gris azulado con la cabeza blanca y un penacho negro. Caza inmóvil a orillas del agua esperando a su presa con paciencia. Anida en colonias llamadas garzales. Puede vivir hasta 25 años en libertad. En los humedales bogotanos es el ave más fácilmente observable y es considerada un bioindicador de ecosistemas acuáticos saludables.',
 'assets/garza_real.webp', FALSE),

('Aguilucho Bogotano', 'Buteo regalis', 'fauna', 'Vulnerable',
 'Ave rapaz de tamaño mediano que habita los bordes de humedales y pastizales de la sabana bogotana. Mide entre 50 y 60 cm con alas largas y cola redondeada. Se alimenta de roedores, lagartijas, ranas e insectos grandes. Realiza vuelos circulares lentos sobre el agua para detectar presas. Su presencia indica que la cadena trófica funciona correctamente. Está catalogado como Vulnerable por la reducción de su hábitat en la sabana.',
 'assets/aguilucho.webp', TRUE),

('Junco (Caña Brava)', 'Schoenoplectus californicus', 'flora', 'Común',
 'Planta emergente fundamental de los humedales altoandinos, alcanza hasta 3 metros de altura. Sus tallos cilíndricos forman juncales que sirven de refugio y sitio de anidación para la Tingua Bogotana. Sus raíces actúan como filtros naturales reteniendo sedimentos y absorbiendo metales pesados. El pueblo Muisca utilizaba sus tallos para elaborar esteras y cestos. Es la especie vegetal más importante para la conservación de aves acuáticas en Bogotá.',
 'assets/junco.webp', FALSE),

('Buchón de Agua', 'Eichhornia crassipes', 'flora', 'Invasora',
 'Planta acuática flotante considerada una de las 100 peores especies invasoras del mundo. Sus flores son violetas y llamativas, pero en condiciones de eutrofización puede duplicar su biomasa en dos semanas. Forma tapetes que bloquean la luz solar, reducen el oxígeno y desplazan la vegetación nativa. En densidades controladas sirve como refugio de peces juveniles y filtra nutrientes. Es un indicador de exceso de contaminación orgánica en el agua.',
 'assets/buchon_de_agua.webp', FALSE),

('Totora', 'Typha latifolia', 'flora', 'Común',
 'Planta emergente robusta que alcanza hasta 2.5 metros de altura. Sus espigas cilíndricas café oscuro son características. Los totorales actúan como zonas de amortiguación contra inundaciones y hábitat clave para aves e insectos. Sus rizomas son comestibles y ricos en almidón. El pueblo Muisca y comunidades andinas usaban sus hojas para tejidos y balsas. Tiene gran capacidad de fitorremediación, absorbiendo nitrógeno y fósforo de aguas contaminadas.',
 'assets/totora.webp', FALSE),

('Zambullidor Andino', 'Podiceps andinus', 'fauna', 'En Peligro',
 'Ave acuática especializada en natación y buceo. Carece de plumas en la cola y tiene pies lobulados, adaptación única para nadar. En Colombia está clasificada En Peligro por la UICN. Se alimenta exclusivamente de peces pequeños y crustáceos capturados buceando. Es extremadamente sensible a la turbidez y contaminación del agua. Su subespecie bogotensis es endémica de la sabana de Bogotá. La degradación de los humedales ha reducido drásticamente su población.',
 'assets/zambullidor.webp', TRUE);

-- ================================================
-- WETLAND-SPECIES RELATIONSHIPS
-- ================================================

INSERT INTO wetland_species (wetland_id, species_id) VALUES
(1, 1), (1, 2), (1, 3),
(2, 1), (2, 2), (2, 5), (2, 7),
(3, 1), (3, 3), (3, 5), (3, 6),
(4, 2), (4, 3), (4, 5), (4, 7),
(5, 4), (5, 2), (5, 8),
(6, 2), (6, 3), (6, 5),
(7, 3), (7, 2), (7, 6),
(8, 2), (8, 3),
(9, 2), (9, 3), (9, 5),
(10, 1), (10, 5),
(11, 1), (11, 2), (11, 3),
(12, 2), (12, 3), (12, 6),
(13, 2), (13, 3), (13, 5),
(14, 1), (14, 2), (14, 3),
(15, 2), (15, 3),
(16, 2), (16, 3), (16, 5),
(17, 2), (17, 3), (17, 8);

-- ================================================
-- INITIAL USER
-- ================================================

INSERT INTO `user` (name, email, password_hash, role) VALUES
('Demo User', 'demo@bogota.env', 'demo123', 'user');
