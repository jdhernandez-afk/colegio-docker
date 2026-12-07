export function validarEstudiante(datos = {}) {
  const {documento, nombre, apellido, grado} = datos ?? {};
  return typeof documento === 'string' && /^\d{1,12}$/.test(documento) &&
    typeof nombre === 'string' && nombre.trim().length > 0 && nombre.length <= 80 &&
    typeof apellido === 'string' && apellido.trim().length > 0 && apellido.length <= 80 &&
    Number.isInteger(grado) && grado >= 0 && grado <= 11;
}
