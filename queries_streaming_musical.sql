use streaming_musical;
-- Queries

-- 1. Listar todas las canciones con el nombre de su álbum y artista.
SELECT c.titulo AS nombre_cancion, a.titulo AS nombre_album, ar.nombre AS nombre_artista
FROM canciones c
JOIN albumes a ON c.album_id = a.album_id
JOIN artistas ar ON a.artista_id = ar.artista_id
ORDER BY ar.nombre, a.titulo, c.titulo;

-- 2. Mostrar usuarios y el plan al que están suscritos.
SELECT u.nombre AS nombre_usuario,
    p.nombre AS nombre_plan,
    p.precio,
    p.descripcion,
    s.estado
FROM usuarios u
JOIN suscripciones s ON u.usuario_id = s.usuario_id
JOIN planes p ON s.plan_id = p.plan_id
ORDER BY u.nombre;

-- 3. Ver playlists de cada usuario junto con cuántas canciones contiene.
SELECT u.nombre AS nombre_usuario,
    p.nombre AS nombre_playlist,
    COUNT(pc.cancion_id) AS total_canciones
FROM playlists p
JOIN usuarios u ON p.usuario_id = u.usuario_id
LEFT JOIN playlist_canciones pc ON p.playlist_id = pc.playlist_id
GROUP BY p.playlist_id, u.nombre, p.nombre
ORDER BY u.nombre, p.nombre;

-- 4. Listar historial de reproducción con nombre de usuario y canción.
SELECT
    u.nombre AS nombre_usuario,
    c.titulo AS nombre_cancion,
    h.fecha_reproduccion
FROM historial_reproduccion h
JOIN usuarios u ON h.usuario_id = u.usuario_id
JOIN canciones c ON h.cancion_id = c.cancion_id
ORDER BY h.fecha_reproduccion DESC, u.nombre;

-- 5. Mostrar canciones y si tienen “likes”, junto con el usuario que dio like.
SELECT c.titulo AS nombre_cancion,
    u.nombre AS nombre_usuario 
    FROM canciones c
LEFT JOIN likes l ON c.cancion_id = l.cancion_id
LEFT JOIN usuarios u ON l.usuario_id = u.usuario_id
ORDER BY c.titulo, u.nombre;

-- 6. Usuarios que tienen más de 1 playlist.
SELECT u.nombre AS nombre_usuario, COUNT(p.playlist_id) AS total_playlists
FROM usuarios u
JOIN playlists p ON u.usuario_id = p.usuario_id
GROUP BY u.usuario_id, u.nombre
HAVING COUNT(p.playlist_id) > 1
ORDER BY total_playlists DESC;

-- 7. Canciones con más reproducciones que el promedio global.
SELECT c.titulo AS nombre_cancion, c.reproducciones FROM canciones c
WHERE c.reproducciones > (SELECT AVG(reproducciones) FROM canciones)
ORDER BY c.reproducciones DESC;

-- 8. Artistas con al menos un álbum que tenga más de 3 canciones.
SELECT DISTINCT ar.nombre AS nombre_artista, a.titulo AS nombre_album, COUNT(c.cancion_id) AS total_canciones
FROM artistas ar
JOIN albumes a ON ar.artista_id = a.artista_id
JOIN canciones c ON a.album_id = c.album_id
GROUP BY a.album_id, ar.nombre, a.titulo
HAVING COUNT(c.cancion_id) > 3
ORDER BY ar.nombre;

-- 9. Usuarios que dieron like a la canción más popular.
SELECT u.nombre AS nombre_usuario, c.titulo AS nombre_cancion, l.fecha_like FROM likes l
JOIN usuarios u ON l.usuario_id = u.usuario_id
JOIN canciones c ON l.cancion_id = c.cancion_id
WHERE c.reproducciones = (SELECT MAX(reproducciones) FROM canciones)
ORDER BY u.nombre;

-- 10. Canciones reproducidas por más de 2 usuarios distintos.
SELECT c.titulo AS nombre_cancion, COUNT(DISTINCT h.usuario_id) AS total_usuarios
FROM canciones c
JOIN historial_reproduccion h ON c.cancion_id = h.cancion_id
GROUP BY c.cancion_id, c.titulo
HAVING COUNT(DISTINCT h.usuario_id) > 2
ORDER BY total_usuarios DESC;

-- 11. Top 5 canciones más reproducidas.
SELECT titulo, reproducciones
FROM canciones 
ORDER BY reproducciones DESC 
LIMIT 5;
 
-- 12. Cantidad total de likes por artista.
SELECT a.nombre AS artista, COUNT(l.like_id) AS likes_totales
FROM artistas a
JOIN albumes al  ON al.artista_id = a.artista_id
JOIN canciones c ON c.album_id = al.album_id
LEFT JOIN likes l ON l.cancion_id = c.cancion_id
GROUP BY a.artista_id, a.nombre
ORDER BY likes_totales DESC;
 
-- 13. Promedio de duración de canciones por género.
SELECT al.genero AS genero, 
	AVG (c.duracion_seg) AS promedio_duracion_seg
FROM canciones c
JOIN albumes al ON c.album_id = al.album_id
GROUP BY al.genero;
 
-- 14. Número de usuarios suscritos a cada plan.
SELECT p.nombre AS plan, 
	COUNT(s.usuario_id) AS usuarios_suscritos
FROM planes p
JOIN suscripciones s ON s.plan_id =p.plan_id
GROUP BY p.nombre;
 
-- 15. El usuario con más reproducciones en el historial.
SELECT u.nombre AS usuario, 
	COUNT(*) AS total_reproducciones
FROM historial_reproduccion h 
JOIN usuarios u ON u.usuario_id = h.usuario_id
GROUP BY u.usuario_id, u.nombre 
ORDER BY total_reproducciones DESC 
LIMIT 1;
 
-- 16. Las 10 canciones más reproducidas.
SELECT titulo, reproducciones 
FROM canciones 
ORDER BY reproducciones DESC 
LIMIT 10;
 
-- 17. Usuarios que tienen plan activo.
SELECT DISTINCT u.nombre AS usuario, s.estado
FROM usuarios u
JOIN suscripciones s ON s.usuario_id = u.usuario_id
WHERE s.estado = 'activa';
 
-- 18. Listar las playlists con su cantidad respectiva de canciones.
SELECT p.nombre AS playlist,
       COUNT(pc.cancion_id) AS total_canciones
FROM playlists p
LEFT JOIN playlist_canciones pc ON pc.playlist_id = p.playlist_id
GROUP BY p.playlist_id, p.nombre;
 
-- 19. Listar las canciones reproducidas el último mes.
SELECT DISTINCT c.titulo AS cancion
FROM historial_reproduccion h
JOIN canciones c ON c.cancion_id = h.cancion_id
WHERE MONTH(h.fecha_reproduccion) >= MONTH(CURRENT_DATE())
ORDER BY cancion;
 
-- 20. Usuarios que escucharon un mismo artista más de 2 veces.
SELECT u.nombre AS usuario,
       a.nombre AS artista
FROM historial_reproduccion h
JOIN usuarios u  ON u.usuario_id = h.usuario_id
JOIN canciones c ON c.cancion_id = h.cancion_id
JOIN albumes al  ON al.album_id  = c.album_id
JOIN artistas a  ON a.artista_id = al.artista_id
GROUP BY u.usuario_id, u.nombre, a.artista_id, a.nombre
HAVING COUNT(*) > 2
ORDER BY u.nombre, a.nombre;

-- 21. Canciones con duración mayor al promedio.
SELECT c.titulo AS nombre_cancion, c.duracion_seg AS duracion_segundos FROM canciones c
WHERE c.duracion_seg > (SELECT AVG(duracion_seg) FROM canciones)
ORDER BY c.duracion_seg DESC;

-- 22. Álbum con más reproducciones totales.
SELECT a.titulo AS nombre_album, ar.nombre AS nombre_artista, SUM(c.reproducciones) AS total_reproducciones
FROM albumes a
JOIN canciones c ON a.album_id = c.album_id
JOIN artistas ar ON a.artista_id = ar.artista_id
GROUP BY a.album_id, a.titulo, ar.nombre
ORDER BY total_reproducciones DESC
LIMIT 1;

-- 23. Género musical más popular según reproducciones.
SELECT a.genero AS genero, SUM(c.reproducciones) AS total_reproducciones
FROM albumes a
JOIN canciones c ON a.album_id = c.album_id
GROUP BY a.genero
ORDER BY total_reproducciones DESC
LIMIT 1;

-- 24. Usuario con más likes dados.
SELECT u.nombre AS nombre_usuario, COUNT(l.like_id) AS total_likes
FROM usuarios u
JOIN likes l ON u.usuario_id = l.usuario_id
GROUP BY u.usuario_id, u.nombre
ORDER BY total_likes DESC
LIMIT 1;

-- 25. Canciones que nunca han sido reproducidas.
SELECT c.titulo AS nombre_cancion
FROM canciones c
LEFT JOIN historial_reproduccion h ON c.cancion_id = h.cancion_id
WHERE h.historial_id IS NULL;

-- 26. Playlists con canciones de más de 2 géneros diferentes.
SELECT p.nombre AS nombre_playlist, COUNT(DISTINCT a.genero) AS total_generos
FROM playlists p
JOIN playlist_canciones pc ON p.playlist_id = pc.playlist_id
JOIN canciones c ON pc.cancion_id = c.cancion_id
JOIN albumes a ON c.album_id = a.album_id
GROUP BY p.playlist_id, p.nombre
HAVING COUNT(DISTINCT a.genero) > 2;

-- 27. Usuarios que escucharon canciones de al menos 3 artistas distintos.
SELECT u.nombre AS nombre_usuario, COUNT(DISTINCT ar.artista_id) AS total_artistas
FROM historial_reproduccion h
JOIN usuarios u ON h.usuario_id = u.usuario_id
JOIN canciones c ON h.cancion_id = c.cancion_id
JOIN albumes a ON c.album_id = a.album_id
JOIN artistas ar ON a.artista_id = ar.artista_id
GROUP BY u.usuario_id, u.nombre
HAVING COUNT(DISTINCT ar.artista_id) >= 3;

-- 28. Ranking de artistas por número de oyentes únicos.
SELECT ar.nombre AS nombre_artista, COUNT(DISTINCT h.usuario_id) AS oyentes_unicos
FROM artistas ar
JOIN albumes a ON ar.artista_id = a.artista_id
JOIN canciones c ON a.album_id = c.album_id
JOIN historial_reproduccion h ON c.cancion_id = h.cancion_id
GROUP BY ar.artista_id, ar.nombre
ORDER BY oyentes_unicos DESC;

-- 29. Plan con mayor ingreso generado (precio * suscriptores).
SELECT p.nombre AS nombre_plan, COUNT(s.usuario_id) AS total_suscriptores, (COUNT(s.usuario_id) * p.precio) AS ingreso_total
FROM planes p
JOIN suscripciones s ON p.plan_id = s.plan_id
GROUP BY p.plan_id, p.nombre, p.precio
ORDER BY ingreso_total DESC
LIMIT 1;

-- 30. Canciones agregadas a playlists en los últimos 7 días.
SELECT c.titulo AS nombre_cancion, pc.playlist_id, p.nombre AS nombre_playlist
FROM playlist_canciones pc
JOIN canciones c ON pc.cancion_id = c.cancion_id
JOIN playlists p ON pc.playlist_id = p.playlist_id
WHERE p.fecha_creacion >= CURDATE() - INTERVAL 7 DAY;

-- 31. Listar los 5 artistas con mayor cantidad de canciones en la plataforma.
SELECT ar.nombre AS nombre_artista, COUNT(c.cancion_id) AS total_canciones FROM artistas ar
JOIN albumes a ON ar.artista_id = a.artista_id
JOIN canciones c ON a.album_id = c.album_id
GROUP BY ar.artista_id, ar.nombre
ORDER BY total_canciones DESC
LIMIT 5;

-- 32. Mostrar los álbumes lanzados después del año 2020 junto con su artista.
SELECT a.titulo AS nombre_album, ar.nombre AS nombre_artista, a.fecha_lanzamiento FROM albumes a
JOIN artistas ar ON a.artista_id = ar.artista_id
WHERE a.fecha_lanzamiento > '2020-12-31'
ORDER BY a.fecha_lanzamiento;

-- 33. Obtener los usuarios que nunca han creado una playlist.
SELECT u.nombre AS nombre_usuario
FROM usuarios u
LEFT JOIN playlists p ON u.usuario_id = p.usuario_id
WHERE p.playlist_id IS NULL;

-- 34. Mostrar las canciones que aparecen en más de 2 playlists distintas.
SELECT c.titulo AS nombre_cancion, COUNT(pc.playlist_id) AS total_playlists
FROM canciones c
JOIN playlist_canciones pc ON c.cancion_id = pc.cancion_id
GROUP BY c.cancion_id, c.titulo
HAVING COUNT(pc.playlist_id) > 2;

-- 35. Listar los artistas que tienen canciones con más de 1,000 reproducciones.
SELECT DISTINCT ar.nombre AS nombre_artista
FROM artistas ar
JOIN albumes a ON ar.artista_id = a.artista_id
JOIN canciones c ON a.album_id = c.album_id
WHERE c.reproducciones > 1000;
-- 36. Mostrar el top 3 de usuarios con más canciones reproducidas en total.
SELECT u.nombre AS nombre_usuario, COUNT(h.cancion_id) AS total_reproducciones
FROM usuarios u
JOIN historial_reproduccion h ON u.usuario_id = h.usuario_id
GROUP BY u.usuario_id, u.nombre
ORDER BY total_reproducciones DESC
LIMIT 3;

-- 37. Listar las playlists que contienen al menos una canción de cada género musical (ajustado a géneros existentes en los 15 registros).
SELECT p.nombre AS nombre_playlist FROM playlists p
JOIN playlist_canciones pc ON p.playlist_id = pc.playlist_id
JOIN canciones c ON pc.cancion_id = c.cancion_id
JOIN albumes a ON c.album_id = a.album_id
GROUP BY p.playlist_id, p.nombre
HAVING COUNT(DISTINCT a.genero) = (SELECT COUNT(DISTINCT genero) FROM albumes);

-- 38. Mostrar los usuarios que tienen una suscripción vencida.
SELECT u.nombre AS nombre_usuario, s.estado, s.fecha_fin
FROM usuarios u
JOIN suscripciones s ON u.usuario_id = s.usuario_id
WHERE s.estado = 'inactiva' OR (s.fecha_fin IS NOT NULL AND s.fecha_fin < CURDATE());

-- 39. Listar canciones que recibieron likes de más de 3 usuarios diferentes.
SELECT c.titulo AS nombre_cancion, COUNT(DISTINCT l.usuario_id) AS total_usuarios_like FROM canciones c
JOIN likes l ON c.cancion_id = l.cancion_id
GROUP BY c.cancion_id, c.titulo
HAVING COUNT(DISTINCT l.usuario_id) > 3;

-- 40. Mostrar los álbumes con la duración promedio de sus canciones.
SELECT a.titulo AS nombre_album, ar.nombre AS nombre_artista, AVG(c.duracion_seg) AS duracion_promedio
FROM albumes a
JOIN canciones c ON a.album_id = c.album_id
JOIN artistas ar ON a.artista_id = ar.artista_id
GROUP BY a.album_id, a.titulo, ar.nombre;

-- 41. Obtener los artistas que no tienen ningún álbum registrado.
SELECT ar.nombre AS nombre_artista
FROM artistas ar
LEFT JOIN albumes a ON ar.artista_id = a.artista_id
WHERE a.album_id IS NULL;

-- 42. Listar los usuarios que nunca han dado like a una canción.
SELECT u.nombre AS nombre_usuario
FROM usuarios u
LEFT JOIN likes l ON u.usuario_id = l.usuario_id
WHERE l.like_id IS NULL;

-- 43. Mostrar las canciones más reproducidas por cada usuario (una por usuario).
SELECT h.usuario_id, u.nombre AS nombre_usuario, c.titulo AS nombre_cancion, MAX(c.reproducciones) AS reproducciones
FROM historial_reproduccion h
JOIN usuarios u ON h.usuario_id = u.usuario_id
JOIN canciones c ON h.cancion_id = c.cancion_id
GROUP BY h.usuario_id, u.nombre, c.cancion_id
ORDER BY h.usuario_id;

-- 44. Listar el top 5 de canciones más agregadas a playlists.
SELECT c.titulo AS nombre_cancion, COUNT(pc.playlist_id) AS total_playlists
FROM canciones c
JOIN playlist_canciones pc ON c.cancion_id = pc.cancion_id
GROUP BY c.cancion_id, c.titulo
ORDER BY total_playlists DESC
LIMIT 5;

-- 45. Mostrar el plan con menor número de usuarios suscritos.
SELECT p.nombre AS nombre_plan, COUNT(s.usuario_id) AS total_suscriptores
FROM planes p
LEFT JOIN suscripciones s ON p.plan_id = s.plan_id
GROUP BY p.plan_id, p.nombre
ORDER BY total_suscriptores ASC
LIMIT 1;

-- 46. Listar las canciones reproducidas por usuarios de un país específico (ejemplo: México).
SELECT DISTINCT c.titulo AS nombre_cancion, u.nombre AS nombre_usuario, u.pais
FROM historial_reproduccion h
JOIN canciones c ON h.cancion_id = c.cancion_id
JOIN usuarios u ON h.usuario_id = u.usuario_id
WHERE u.pais = 'México';

-- 47. Mostrar los artistas cuyo género principal coincide con el género más popular en reproducciones.
SELECT ar.nombre AS nombre_artista, ar.genero_principal
FROM artistas ar
WHERE ar.genero_principal = ( SELECT a.genero FROM albumes a
    JOIN canciones c ON a.album_id = c.album_id
    GROUP BY a.genero
    ORDER BY SUM(c.reproducciones) DESC
    LIMIT 1
);
-- 48. Listar los usuarios que tienen al menos una playlist con más de 5 canciones.
SELECT u.nombre AS nombre_usuario, p.nombre AS nombre_playlist, COUNT(pc.cancion_id) AS total_canciones FROM usuarios u
JOIN playlists p ON u.usuario_id = p.usuario_id
JOIN playlist_canciones pc ON p.playlist_id = pc.playlist_id
GROUP BY u.usuario_id, u.nombre, p.playlist_id, p.nombre
HAVING COUNT(pc.cancion_id) > 5;

-- 49. Mostrar los usuarios que comparten canciones en común en sus playlists.
SELECT u1.nombre AS usuario_1, u2.nombre AS usuario_2, COUNT(DISTINCT pc1.cancion_id) AS canciones_compartidas
FROM playlist_canciones pc1
JOIN playlists p1 ON pc1.playlist_id = p1.playlist_id
JOIN usuarios u1 ON p1.usuario_id = u1.usuario_id
JOIN playlist_canciones pc2 ON pc1.cancion_id = pc2.cancion_id
JOIN playlists p2 ON pc2.playlist_id = p2.playlist_id
JOIN usuarios u2 ON p2.usuario_id = u2.usuario_id
WHERE u1.usuario_id < u2.usuario_id
GROUP BY u1.usuario_id, u2.usuario_id
HAVING COUNT(DISTINCT pc1.cancion_id) > 0;

-- 50. Listar los artistas que tienen canciones en playlists de más de 5 usuarios diferentes.
SELECT ar.nombre AS nombre_artista, COUNT(DISTINCT p.usuario_id) AS total_usuarios
FROM artistas ar
JOIN albumes a ON ar.artista_id = a.artista_id
JOIN canciones c ON a.album_id = c.album_id
JOIN playlist_canciones pc ON c.cancion_id = pc.cancion_id
JOIN playlists p ON pc.playlist_id = p.playlist_id
GROUP BY ar.artista_id, ar.nombre
HAVING COUNT(DISTINCT p.usuario_id) > 5;