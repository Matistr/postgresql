-- Active: 1763142553056@@127.0.0.1@5432@desafio_matias_sepulveda_007

-- Crear base de datos
CREATE DATABASE desafio3_Mati_Sepu_123;

-- Conectarse a la base de datos
\c desafio3_Mati_Sepu_123;

-- TABLA USUARIOS
CREATE TABLE usuarios (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    rol VARCHAR(50) NOT NULL
);

-- INSERTAR 5 USUARIOS
INSERT INTO usuarios (email, nombre, apellido, rol) VALUES
('admin@example.com', 'Juan', 'Pérez', 'administrador'),
('user1@example.com', 'Ana', 'López', 'usuario'),
('user2@example.com', 'Diego', 'Soto', 'usuario'),
('user3@example.com', 'Laura', 'Muñoz', 'usuario'),
('user4@example.com', 'Pedro', 'Suárez', 'usuario');

-- TABLA POSTS
CREATE TABLE posts (
    id SERIAL PRIMARY KEY,
    titulo VARCHAR NOT NULL,
    contenido TEXT NOT NULL,
    fecha_creacion TIMESTAMP NOT NULL,
    fecha_actualizacion TIMESTAMP NOT NULL,
    destacado BOOLEAN,
    usuario_id BIGINT REFERENCES usuarios(id)
);

-- INSERTAR 5 POSTS
INSERT INTO posts (titulo, contenido, fecha_creacion, fecha_actualizacion, destacado, usuario_id) VALUES
('Post Admin 1', 'Contenido del post 1', NOW(), NOW(), true, 1),
('Post Admin 2', 'Contenido del post 2', NOW(), NOW(), false, 1),
('Post User 1', 'Contenido del post 3', NOW(), NOW(), true, 2),
('Post User 2', 'Contenido del post 4', NOW(), NOW(), false, 3),
('Post Sin Autor', 'Contenido del post 5', NOW(), NOW(), false, NULL);

-- TABLA COMENTARIOS
CREATE TABLE comentarios (
    id SERIAL PRIMARY KEY,
    contenido TEXT NOT NULL,
    fecha_creacion TIMESTAMP NOT NULL,
    usuario_id BIGINT REFERENCES usuarios(id),
    post_id BIGINT REFERENCES posts(id)
);

-- INSERTAR 5 COMENTARIOS
INSERT INTO comentarios (contenido, fecha_creacion, usuario_id, post_id) VALUES
('Comentario 1', NOW(), 1, 1),
('Comentario 2', NOW(), 2, 1),
('Comentario 3', NOW(), 3, 1),
('Comentario 4', NOW(), 1, 2),
('Comentario 5', NOW(), 2, 2);

-- CONSULTA 2: Cruce usuarios y posts
SELECT u.nombre, u.email, p.titulo, p.contenido
FROM usuarios u
INNER JOIN posts p ON u.id = p.usuario_id;

-- CONSULTA 3: Posts de administradores
SELECT p.id, p.titulo, p.contenido
FROM posts p
INNER JOIN usuarios u ON p.usuario_id = u.id
WHERE u.rol = 'administrador';

-- CONSULTA 4: Cantidad de posts por usuario
SELECT u.id, u.email, COUNT(p.id) AS total_posts
FROM usuarios u
LEFT JOIN posts p ON u.id = p.usuario_id
GROUP BY u.id, u.email;

-- CONSULTA 5: Usuario con más posts
SELECT u.email
FROM usuarios u
INNER JOIN posts p ON u.id = p.usuario_id
GROUP BY u.id, u.email
ORDER BY COUNT(p.id) DESC
LIMIT 1;

-- CONSULTA 6: Fecha del último post de cada usuario
SELECT u.id, u.email, MAX(p.fecha_creacion) AS ultima_fecha
FROM usuarios u
LEFT JOIN posts p ON u.id = p.usuario_id
GROUP BY u.id, u.email;

-- CONSULTA 7: Post con más comentarios
SELECT p.titulo, p.contenido
FROM posts p
LEFT JOIN comentarios c ON p.id = c.post_id
GROUP BY p.id, p.titulo, p.contenido
ORDER BY COUNT(c.id) DESC
LIMIT 1;

-- CONSULTA 8: Posts con comentarios y email del autor del comentario
SELECT p.titulo, p.contenido AS contenido_post, c.contenido AS contenido_comentario, u.email
FROM posts p
LEFT JOIN comentarios c ON p.id = c.post_id
LEFT JOIN usuarios u ON c.usuario_id = u.id;

-- CONSULTA 9: Último comentario de cada usuario
SELECT u.id, u.email, c.contenido
FROM usuarios u
INNER JOIN comentarios c ON u.id = c.usuario_id
WHERE c.fecha_creacion = (
    SELECT MAX(c2.fecha_creacion)
    FROM comentarios c2
    WHERE c2.usuario_id = u.id
);

-- CONSULTA 10: Usuarios que no han escrito comentarios
SELECT u.email
FROM usuarios u
LEFT JOIN comentarios c ON u.id = c.usuario_id
GROUP BY u.id, u.email
HAVING COUNT(c.id) = 0;
