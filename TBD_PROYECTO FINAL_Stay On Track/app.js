let usuarioActual = null;
let cacheEstudiantes = [];

const radios = document.querySelectorAll('input[name="modalidad"]');
const bloqueCalif = document.getElementById('bloqueCalificaciones');
const bloqueTest = document.getElementById('bloqueTest');

radios.forEach(r => r.addEventListener('change', () => {
    const sel = document.querySelector('input[name="modalidad"]:checked').value;
    bloqueCalif.classList.toggle('oculto', sel === 'test');
    bloqueTest.classList.toggle('oculto', sel === 'calificaciones');
}));

function mostrarMensaje(texto, esError = false) {
    const box = document.getElementById('mensaje');
    box.textContent = texto;
    box.style.display = 'block';
    box.style.background = esError ? '#fee2e2' : '#dcfce7';
    box.style.color = esError ? '#b91c1c' : '#15803d';
    setTimeout(() => { box.style.display = 'none'; }, 5000);
}

function claseBadge(estatus) {
    if (estatus === 'Riesgo Alto') return 'riesgo-alto';
    if (estatus === 'Riesgo Moderado') return 'riesgo-moderado';
    if (estatus === 'Sin Riesgo') return 'sin-riesgo';
    return 'sin-evaluar';
}

function autocompletar(user) {
    document.getElementById('loginUser').value = user;
    document.getElementById('loginPass').value = '1234';
}

function actualizarCamposRol() {
    const rol = document.getElementById('newRol').value;
    document.getElementById('bloqueHijo').classList.toggle('oculto', rol !== 'padre');
    document.getElementById('bloqueGrupoDocente').classList.toggle('oculto', rol !== 'docente');
}

document.getElementById('formLogin').addEventListener('submit', async (e) => {
    e.preventDefault();
    const res = await fetch('api.php?accion=login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            username: document.getElementById('loginUser').value,
            password: document.getElementById('loginPass').value
        })
    });
    const out = await res.json();
    if (out.ok) {
        verificarSesion();
    } else {
        mostrarMensaje(out.error, true);
    }
});

async function cerrarSesion() {
    await fetch('api.php?accion=logout');
    usuarioActual = null;
    document.getElementById('vistaApp').classList.add('oculto');
    document.getElementById('barraUsuario').classList.add('oculto');
    document.getElementById('vistaLogin').classList.remove('oculto');
}

async function verificarSesion() {
    const res = await fetch('api.php?accion=sesion');
    const data = await res.json();

    if (!data.autenticado) {
        document.getElementById('vistaLogin').classList.remove('oculto');
        document.getElementById('vistaApp').classList.add('oculto');
        return;
    }

    usuarioActual = data.usuario;
    const rol = usuarioActual.rol;
    const nombresRol = { admin: 'Director (Control Total)', docente: 'Maestro (Evaluaciones)', padre: 'Padre de Familia (Solo Lectura)' };

    document.getElementById('vistaLogin').classList.add('oculto');
    document.getElementById('vistaApp').classList.remove('oculto');
    document.getElementById('barraUsuario').classList.remove('oculto');
    document.getElementById('lblNombreUsuario').textContent = usuarioActual.nombre_mostrar;
    document.getElementById('lblRolUsuario').textContent = nombresRol[rol];
    document.getElementById('lblDbUser').textContent = data.db_user;

    const main = document.getElementById('vistaApp');
    const esPadre = rol === 'padre';
    const esAdmin = rol === 'admin';

    main.classList.toggle('solo-lectura', esPadre);
    document.getElementById('colFormularios').classList.toggle('oculto', esPadre);
    document.getElementById('bannerPadre').classList.toggle('oculto', !esPadre);
    document.getElementById('cardHistorialPadre').classList.toggle('oculto', !esPadre);

    document.getElementById('cardGestionEstudiantes').classList.toggle('oculto', !esAdmin);
    document.getElementById('cardGestionUsuarios').classList.toggle('oculto', !esAdmin);
    document.getElementById('cardTablaUsuarios').classList.toggle('oculto', !esAdmin);
    document.getElementById('colAccionesEst').classList.toggle('oculto', !esAdmin);
    document.getElementById('colAccionesAlerta').classList.toggle('oculto', !esAdmin);

    document.getElementById('tituloTablaEstudiantes').textContent = esPadre
        ? 'Seguimiento de Lectoescritura del Estudiante'
        : 'Monitoreo General';

    actualizarCamposRol();
    cargarDatos();
}

async function cargarDatos() {
    const res = await fetch('api.php?accion=listar');
    const data = await res.json();
    const rol = usuarioActual.rol;
    cacheEstudiantes = data.estudiantes || [];

    // Tabla Estudiantes
    document.getElementById('tablaEstudiantes').innerHTML = cacheEstudiantes.map(e => `
        <tr>
            <td><strong>${e.matricula}</strong></td>
            <td>${e.estudiante}</td>
            <td>${e.grupo}</td>
            <td>${e.docente}</td>
            <td>${e.promedio_historico}</td>
            <td><span class="badge ${claseBadge(e.estatus_lectoescritura)}">${e.estatus_lectoescritura}</span></td>
            ${rol === 'admin' ? `
                <td>
                    <button class="btn-mini btn-edit" onclick="prepararEdicion(${e.id_estudiante})">Editar</button>
                    <button class="btn-mini btn-del" onclick="eliminarEstudiante(${e.id_estudiante})">Eliminar</button>
                </td>
            ` : ''}
        </tr>
    `).join('');

    // Tabla Alertas
    document.getElementById('tablaAlertas').innerHTML = (data.alertas || []).map(a => `
        <tr>
            <td><strong>${a.nombre_completo}</strong> (${a.grupo})</td>
            <td>${a.modalidad.toUpperCase()}</td>
            <td>${a.promedio}</td>
            <td><span class="badge ${claseBadge(a.nivel_riesgo)}">${a.nivel_riesgo}</span></td>
            <td>${a.accion_sugerida}</td>
            ${rol === 'admin' ? `
                <td><button class="btn-mini btn-del" onclick="eliminarAlerta(${a.id_alerta})">Atendida</button></td>
            ` : ''}
        </tr>
    `).join('');

    if (rol === 'padre') {
        document.getElementById('tablaHistorialPadre').innerHTML = (data.historial || []).map(h => `
            <tr>
                <td>${h.fecha_evaluacion.split(' ')[0]}</td>
                <td>${h.modalidad.toUpperCase()}</td>
                <td>${h.calif_lectura ?? '-'}</td>
                <td>${h.calif_escritura ?? '-'}</td>
                <td>${h.puntaje_test ?? '-'}</td>
                <td><strong>${h.promedio}</strong></td>
                <td>${h.observaciones || 'Sin observaciones'}</td>
            </tr>
        `).join('');
        return;
    }

    // Llenar selects para Docente y Admin
    const optsEst = cacheEstudiantes.map(e =>
        `<option value="${e.id_estudiante}">${e.matricula} - ${e.estudiante} (${e.grupo})</option>`
    ).join('');
    document.getElementById('evalEstudiante').innerHTML = optsEst;

    if (rol === 'admin') {
        document.getElementById('newHijo').innerHTML = optsEst;
        document.getElementById('grupo').innerHTML = (data.grupos || []).map(g =>
            `<option value="${g.id_grupo}">${g.descripcion}</option>`
        ).join('');

        document.getElementById('tablaUsuarios').innerHTML = (data.usuarios || []).map(u => {
            let asignacion = 'Dirección General';
            if (u.rol === 'padre') asignacion = `Hijo/a: ${u.hijo || 'Sin vincular'}`;
            if (u.rol === 'docente') asignacion = `Grupo: ${u.grupo_docente || 'Sin grupo'}`;

            return `
                <tr>
                    <td><strong>${u.username}</strong></td>
                    <td>${u.nombre_mostrar}</td>
                    <td>${u.rol.toUpperCase()}</td>
                    <td>${asignacion}</td>
                    <td>
                        ${Number(u.id_usuario) !== Number(usuarioActual.id_usuario)
                            ? `<button class="btn-mini btn-del" onclick="eliminarUsuario(${u.id_usuario})">Eliminar</button>`
                            : '<span style="color:#64748b; font-size:0.78rem;">Sesión actual</span>'}
                    </td>
                </tr>
            `;
        }).join('');
    }
}

// Evaluar
document.getElementById('formEvaluacion').addEventListener('submit', async (e) => {
    e.preventDefault();
    const modalidad = document.querySelector('input[name="modalidad"]:checked').value;
    const res = await fetch('api.php?accion=evaluar', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            id_estudiante: document.getElementById('evalEstudiante').value,
            modalidad,
            calif_lectura: document.getElementById('califLectura').value,
            calif_escritura: document.getElementById('califEscritura').value,
            puntaje_test: document.getElementById('puntajeTest').value,
            observaciones: document.getElementById('observaciones').value
        })
    });
    const out = await res.json();
    if (out.ok) {
        mostrarMensaje(out.mensaje);
        document.getElementById('observaciones').value = '';
        cargarDatos();
    } else {
        mostrarMensaje(out.error, true);
    }
});

// CRUD Estudiantes
function prepararEdicion(id) {
    const est = cacheEstudiantes.find(x => Number(x.id_estudiante) === Number(id));
    if (!est) return;
    document.getElementById('editIdEstudiante').value = est.id_estudiante;
    document.getElementById('matricula').value = est.matricula;
    document.getElementById('nombreEstudiante').value = est.estudiante;
    document.getElementById('edad').value = est.edad;
    document.getElementById('grupo').value = est.id_grupo;
    document.getElementById('tituloFormEstudiante').textContent = 'Editar Estudiante';
    document.getElementById('btnGuardarEstudiante').textContent = 'Actualizar Datos';
    document.getElementById('btnCancelarEdicion').classList.remove('oculto');
}

function cancelarEdicion() {
    document.getElementById('formEstudiante').reset();
    document.getElementById('editIdEstudiante').value = '';
    document.getElementById('tituloFormEstudiante').textContent = 'Registrar Nuevo Estudiante';
    document.getElementById('btnGuardarEstudiante').textContent = 'Guardar Estudiante';
    document.getElementById('btnCancelarEdicion').classList.add('oculto');
}

document.getElementById('formEstudiante').addEventListener('submit', async (e) => {
    e.preventDefault();
    const idEdit = document.getElementById('editIdEstudiante').value;
    const accion = idEdit ? 'editar_estudiante' : 'crear_estudiante';
    const res = await fetch(`api.php?accion=${accion}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            id_estudiante: idEdit,
            matricula: document.getElementById('matricula').value,
            nombre_completo: document.getElementById('nombreEstudiante').value,
            edad: document.getElementById('edad').value,
            id_grupo: document.getElementById('grupo').value
        })
    });
    const out = await res.json();
    if (out.ok) {
        mostrarMensaje(out.mensaje);
        cancelarEdicion();
        cargarDatos();
    } else {
        mostrarMensaje(out.error, true);
    }
});

async function eliminarEstudiante(id) {
    if (!confirm('¿Eliminar estudiante? También se eliminarán sus evaluaciones y alertas.')) return;
    const res = await fetch('api.php?accion=eliminar_estudiante', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id_estudiante: id })
    });
    const out = await res.json();
    if (out.ok) {
        mostrarMensaje(out.mensaje);
        cargarDatos();
    } else {
        mostrarMensaje(out.error, true);
    }
}

async function eliminarAlerta(id) {
    const res = await fetch('api.php?accion=eliminar_alerta', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id_alerta: id })
    });
    const out = await res.json();
    if (out.ok) {
        mostrarMensaje(out.mensaje);
        cargarDatos();
    } else {
        mostrarMensaje(out.error, true);
    }
}

// Crear y Eliminar Usuario
document.getElementById('formUsuario').addEventListener('submit', async (e) => {
    e.preventDefault();
    const res = await fetch('api.php?accion=crear_usuario', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            username: document.getElementById('newUsername').value,
            password: document.getElementById('newPass').value,
            nombre_mostrar: document.getElementById('newNombre').value,
            rol: document.getElementById('newRol').value,
            id_estudiante: document.getElementById('newHijo').value,
            grado: document.getElementById('newGrado').value,
            seccion: document.getElementById('newSeccion').value
        })
    });
    const out = await res.json();
    if (out.ok) {
        mostrarMensaje(out.mensaje);
        e.target.reset();
        actualizarCamposRol();
        cargarDatos();
    } else {
        mostrarMensaje(out.error, true);
    }
});

async function eliminarUsuario(id) {
    if (!confirm('¿Eliminar esta cuenta de usuario?')) return;
    const res = await fetch('api.php?accion=eliminar_usuario', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id_usuario: id })
    });
    const out = await res.json();
    if (out.ok) {
        mostrarMensaje(out.mensaje);
        cargarDatos();
    } else {
        mostrarMensaje(out.error, true);
    }
}

verificarSesion();









