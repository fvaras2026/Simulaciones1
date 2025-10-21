delimiter ;

drop procedure if exists avaluo30.genera_conjunto_muestras;

delimiter //

-- respaldar previamente sin_valor_terreno y bc_sin_valor_terreno!

-- genera conjunto de muestras con BC's e hijos asociados
create 
-- definer = jnavarro 
procedure avaluo30.genera_conjunto_muestras(
    out p_id_conjunto_predios int
) modifies sql data
begin
    /*
    update av30_muestras.muestra 
       set sin_valor_terreno = 0,
           bc_sin_valor_terreno = 0,
           hijos_sin_valor_terreno = 0;

    update av30_muestras.muestra m
      join av30_catastro.catastro c
            on c.eac = '19'
           and c.activo = 1
      join av30_catastro.predio p
            on p.id_catastro = c.id 
           and p.rol = m.rol
           and p.tipo = 'RI'
           and coalesce(p.tiene_bien_comun, 0) = 0
       set m.sin_valor_terreno = 1
     where exists (
    select 1
      from av30_catastro.linea l
      join av30_catastro.catastro cs
            on cs.id = l.id_catastro
      join av30_proceso.param_compuesto pv
            on pv.eac = cs.eac
           and pv.nombre = 'valor_terreno'
           and pv.activo = 1
      join av30_proceso.param_compuesto pdp
            on pdp.eac = cs.eac
           and pdp.nombre = 'datos_terreno_predio'
           and pdp.activo = 1
      left join av30_proceso.param_compuesto pdl
            on pdl.eac = cs.eac
           and pdl.nombre = 'datos_terreno_linea'
           and pdl.activo = 1
      left join av30_param_terreno.datos_terreno_predio dp 
            on dp.id_param = pdp.id
           and dp.rol = p.rol 
      left join av30_param_terreno.datos_terreno_linea dl
            on dl.id_param = pdl.id
           and dl.rol = p.rol 
           and dl.num_linea = l.num_linea
      left join av30_param_terreno.valor_terreno v
            on v.id_param = pv.id 
           and v.cod_comuna = p.cod_comuna 
           and v.cod_ah = coalesce(dl.cod_ah, dp.cod_ah)
     where l.id_catastro = c.id
       and l.rol = p.rol
       and l.tipo_terreno = 1
       and v.valor is null);

    update av30_muestras.muestra m
      join av30_catastro.catastro c
            on c.eac = '19'
           and c.activo = 1
      join av30_catastro.predio p
            on p.id_catastro = c.id 
           and p.rol = m.rol
           and p.tiene_bien_comun = 1
       set m.bc_sin_valor_terreno = 1
     where exists (
    select 1
      from av30_catastro.bien_comun bc
      join av30_catastro.catastro cs
            on cs.id = bc.id_catastro
      join av30_catastro.predio b 
            on b.id_catastro = cs.id
           and b.rol = bc.rol_bien_comun 
           and b.tipo = 'BC'
      join av30_catastro.linea l
            on l.id_catastro = bc.id_catastro
           and l.rol = b.rol
           and l.tipo_terreno = 1
      join av30_proceso.param_compuesto pv
            on pv.eac = cs.eac
           and pv.nombre = 'valor_terreno'
           and pv.activo = 1
      join av30_proceso.param_compuesto pdp
            on pdp.eac = cs.eac
           and pdp.nombre = 'datos_terreno_predio'
           and pdp.activo = 1
      left join av30_proceso.param_compuesto pdl
            on pdl.eac = cs.eac
           and pdl.nombre = 'datos_terreno_linea'
           and pdl.activo = 1
      left join av30_param_terreno.datos_terreno_predio dp 
            on dp.id_param = pdp.id
           and dp.rol = p.rol 
      left join av30_param_terreno.datos_terreno_linea dl
            on dl.id_param = pdl.id
           and dl.rol = p.rol 
           and dl.num_linea = l.num_linea
      left join av30_param_terreno.valor_terreno v
            on v.id_param = pv.id 
           and v.cod_comuna = p.cod_comuna 
           and v.cod_ah = coalesce(dl.cod_ah, dp.cod_ah)
     where bc.id_catastro = c.id
       and bc.rol_predio = p.rol
       and v.valor is null);

    update av30_muestras.muestra m
      join av30_catastro.catastro c
            on c.eac = '19'
           and c.activo = 1
      join av30_catastro.predio p
            on p.id_catastro = c.id 
           and p.rol = m.rol
           and p.tipo = 'RP'
       set m.hijos_sin_valor_terreno = 1
     where exists (
    select 1
      from av30_catastro.predio h
      join av30_catastro.catastro cs
            on cs.id = h.id_catastro
      join av30_catastro.linea l
            on l.id_catastro = h.id_catastro
           and l.rol = h.rol
           and l.tipo_terreno = 1
      join av30_proceso.param_compuesto pv
            on pv.eac = cs.eac
           and pv.nombre = 'valor_terreno'
           and pv.activo = 1
      join av30_proceso.param_compuesto pdp
            on pdp.eac = cs.eac
           and pdp.nombre = 'datos_terreno_predio'
           and pdp.activo = 1
      left join av30_proceso.param_compuesto pdl
            on pdl.eac = cs.eac
           and pdl.nombre = 'datos_terreno_linea'
           and pdl.activo = 1
      left join av30_param_terreno.datos_terreno_predio dp 
            on dp.id_param = pdp.id
           and dp.rol = p.rol 
      left join av30_param_terreno.datos_terreno_linea dl
            on dl.id_param = pdl.id
           and dl.rol = p.rol 
           and dl.num_linea = l.num_linea
      left join av30_param_terreno.valor_terreno v
            on v.id_param = pv.id 
           and v.cod_comuna = p.cod_comuna 
           and v.cod_ah = coalesce(dl.cod_ah, dp.cod_ah)
     where h.id_catastro = c.id
       and h.rol_padre = p.rol
       and h.tipo = 'PA'
       and v.valor is null);
    */

    insert into av30_simulacion.cp_conjunto_predios( -- genero conjunto 337
        id_catastro,
        descripcion
    )
    select id,
           concat('muestras para CCA, ', substr(now(), 1, 10))
      from av30_catastro.catastro c
     where c.eac = '19'
       and c.activo = 1;
    
    set p_id_conjunto_predios := last_insert_id();

    insert into av30_simulacion.cp_predio(
           id_conjunto_predios,
           rol
    )
    select p_id_conjunto_predios,
           m.rol 
      from av30_muestras.muestra m
     where coalesce(m.sin_valor_terreno, 0) = 0
       and coalesce(m.bc_sin_valor_terreno, 0) = 0
       and coalesce(m.hijos_sin_valor_terreno, 0) = 0;

    call avaluo30.completa_conjunto_predios(p_id_conjunto_predios);
end;
//

delimiter ;
