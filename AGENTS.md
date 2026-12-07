# Reglas para asistentes

## Aprobacion e integracion

- Los titulos y las descripciones de los Pull Requests se escriben en ingles.

- Todo cambio destinado a `main` debe pasar por un Pull Request. No hacer push directo a `main`.
- Nunca fusionar un PR sin la aprobacion explicita de Gabriel (`@gabrielhuav`) para ese PR y su version final revisada.
- Antes de pedir aprobacion, presentar el enlace del PR, el commit revisado, los cambios, las pruebas ejecutadas, sus resultados y cualquier limitacion pendiente.
- Una solicitud de revision, correccion o pruebas no autoriza la fusion. Que las pruebas pasen tampoco autoriza la fusion.
- Si aparecen commits nuevos despues de la aprobacion, repetir las comprobaciones afectadas y solicitar una nueva aprobacion antes de fusionar.
- No activar auto-merge, aprobar en nombre de Gabriel ni eludir protecciones de `main` fuera de la excepcion de administrador autorizada abajo.
- Excepcion autorizada por Gabriel: el administrador puede integrar mediante PR sus PR propios y los de colaboradores sin la revision aprobatoria de GitHub, exclusivamente despues de la aprobacion explicita de Gabriel para ese PR y su commit final. Se permite usar la opcion de integracion de administrador solo para esa excepcion.
- La excepcion no permite push directo a `main`, force-push, borrado de la rama, omitir comprobaciones ni activar auto-merge. El workflow obligatorio de Godot debe pasar para el commit final y la rama debe estar actualizada con `main`.
- Las revisiones de colaboradores siguen siendo obligatorias para quienes no usan la excepcion de administrador. La aprobacion en el chat y las revisiones obligatorias de GitHub son requisitos separados cuando no aplica dicha excepcion.

## Desarrollo y validacion

- Usar ramas de trabajo y mantener los cambios ajenos intactos.
- Usar Godot 4.6.x, actualmente 4.6.3. No migrar la version del motor como efecto secundario de editar escenas.
- El proyecto Godot esta en `freedom-knight/`, no en la raiz ni en `juego/`.
- Revisar `freedom-knight/project.godot` y la configuracion actual de exportacion antes de modificar el juego; no depender de documentos retirados del repositorio.
- Probar las funciones afectadas y sus regresiones. Distinguir las pruebas automatizadas de las pruebas visuales, Android y LAN en dispositivos fisicos.
- Nunca solicitar ni registrar contrasenas de firma. No versionar keystores, credenciales ni nuevos binarios de exportacion.
