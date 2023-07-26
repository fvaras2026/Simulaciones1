insert into av30_param_giro.sin_sobretasa(
    id_proceso,
    rol)
 
select 
    id_proceso,
    rol
  from avaluo20.brsimsobretasa;
