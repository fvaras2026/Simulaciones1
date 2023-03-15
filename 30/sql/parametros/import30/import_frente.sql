insert into av30_param_terreno.frente(
    id_proceso,
    rol,
    num_linea,
    frente)
 
select 
    id_proceso,
    rol,
    num_linea,
    frente
  from avaluo30._frente;