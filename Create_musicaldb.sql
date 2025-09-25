-- creación de la database
-- Eliminamos la base de datos si existe y la creamos de nuevo
DROP DATABASE IF EXISTS streaming_musical;
CREATE DATABASE streaming_musical;
USE streaming_musical;

-- USUARIOS
-- nombre, email, país, fecha de registro
CREATE TABLE usuarios (
  usuario_id     INT AUTO_INCREMENT PRIMARY KEY,
  nombre         VARCHAR(100) NOT NULL,
  email          VARCHAR(120) UNIQUE NOT NULL,
  pais           VARCHAR(60),
  fecha_registro DATE NOT NULL
);

--  PLANES
-- nombre del plan, precio, descripción
CREATE TABLE planes (
  plan_id      INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(80) NOT NULL,
  precio       DECIMAL(6,2) NOT NULL,
  descripcion  VARCHAR(255)
);

--  SUSCRIPCIONES
-- usuario suscrito, plan asociado, fecha de inicio, fecha de fin, estado suscripción
CREATE TABLE suscripciones (
  suscripcion_id  INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id      INT NOT NULL,
  plan_id         INT NOT NULL,
  fecha_inicio    DATE NOT NULL,
  fecha_fin       DATE,
  estado          ENUM('activa', 'inactiva', 'cancelada') NOT NULL DEFAULT 'activa',
  FOREIGN KEY (usuario_id) REFERENCES usuarios(usuario_id),
  FOREIGN KEY (plan_id)    REFERENCES planes(plan_id)
);

--  ARTISTAS
-- nombre, país, género musical principal
CREATE TABLE artistas (
  artista_id          INT AUTO_INCREMENT PRIMARY KEY,
  nombre              VARCHAR(120) NOT NULL,
  pais                VARCHAR(60),
  genero_principal    VARCHAR(60) NOT NULL
);

-- ===================================
-- 5. ÁLBUMES
-- artista, título del álbum, fecha de lanzamiento, género
-- ===================================
CREATE TABLE albumes (
  album_id            INT AUTO_INCREMENT PRIMARY KEY,
  artista_id          INT NOT NULL,
  titulo              VARCHAR(150) NOT NULL,
  fecha_lanzamiento   DATE NOT NULL,
  genero              VARCHAR(60) NOT NULL,
  FOREIGN KEY (artista_id) REFERENCES artistas(artista_id)
);

-- 6. CANCIONES
-- álbum asociado, título, duración, número de reproducciones, playlist asociadas
CREATE TABLE canciones (
  cancion_id       INT AUTO_INCREMENT PRIMARY KEY,
  album_id         INT NOT NULL,
  titulo           VARCHAR(150) NOT NULL,
  duracion_seg     INT NOT NULL,
  reproducciones   BIGINT DEFAULT 0,
  FOREIGN KEY (album_id) REFERENCES albumes(album_id)
);


-- 7. PLAYLISTS
-- usuario asociado, nombre, fecha de creación, canciones asociadas
CREATE TABLE playlists (
  playlist_id     INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id      INT NOT NULL,
  nombre          VARCHAR(150) NOT NULL,
  fecha_creacion  DATE NOT NULL,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(usuario_id)
);

-- Tabla intermedia: relación entre playlists y canciones
CREATE TABLE playlist_canciones (
  playlist_id  INT NOT NULL,
  cancion_id   INT NOT NULL,
  PRIMARY KEY (playlist_id, cancion_id),
  FOREIGN KEY (playlist_id) REFERENCES playlists(playlist_id),
  FOREIGN KEY (cancion_id) REFERENCES canciones(cancion_id)
);

--  HISTORIAL DE REPRODUCCIÓN
-- usuario asociado, canción asociada, fecha de reproducción
CREATE TABLE historial_reproduccion (
  historial_id     BIGINT AUTO_INCREMENT PRIMARY KEY,
  usuario_id       INT NOT NULL,
  cancion_id       INT NOT NULL,
  fecha_reproduccion TIMESTAMP NOT NULL,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(usuario_id),
  FOREIGN KEY (cancion_id) REFERENCES canciones(cancion_id)
);

--  LIKES
-- id, usuario asociado, canción asociada, fecha de like
CREATE TABLE likes (
  like_id       BIGINT AUTO_INCREMENT PRIMARY KEY,
  usuario_id    INT NOT NULL,
  cancion_id    INT NOT NULL,
  fecha_like    DATE NOT NULL,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(usuario_id),
  FOREIGN KEY (cancion_id) REFERENCES canciones(cancion_id)
);

