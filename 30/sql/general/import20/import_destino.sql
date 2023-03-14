insert into av30_general.destino(
    codigo,
    nombre)
 
select 
    cod_destino,
    descripcion
  from avaluo20.destino;
