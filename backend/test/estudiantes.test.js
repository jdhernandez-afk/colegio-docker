import {test} from 'node:test';
import assert from 'node:assert/strict';
import {validarEstudiante} from '../src/estudiantes.js';
const estudiante={documento:'1234',nombre:'Ana',apellido:'Pérez',grado:5};
test('Acepta estudiante válido',()=>assert.equal(validarEstudiante(estudiante),true));
test('Rechaza grado fuera de rango',()=>assert.equal(validarEstudiante({...estudiante,grado:12}),false));
test('Rechaza documento inválido',()=>assert.equal(validarEstudiante({...estudiante,documento:'abc'}),false));
test('Rechaza nombre vacío',()=>assert.equal(validarEstudiante({...estudiante,nombre:' '}),false));
test('Rechaza cuerpo nulo',()=>assert.equal(validarEstudiante(null),false));
