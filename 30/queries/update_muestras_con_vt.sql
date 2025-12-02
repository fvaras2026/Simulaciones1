-- esto se realiza una vez, genero id 98
insert into av30_simulacion.cp_conjunto_predios(id_catastro, descripcion)
select c.id,
       'muestras con BCs e hijos'
  from av30_catastro.catastro c
 where c.eac = '19'
   and c.activo = 1;

insert into av30_simulacion.cp_predio(id_conjunto_predios, rol)
select 98
       rol
  from av30_muestras.muestra m;

call avaluo30.completa_conjunto_predios(98);

-- TODO: mejorar lo que sigue para soportar que se realice varias veces
drop table av30_muestras.predios_sin_valor_terreno;
create table av30_muestras.predios_sin_valor_terreno as
select distinct cp.rol
  from av30_simulacion.cp_conjunto_predios ccp
  join av30_catastro.catastro c
        on c.id = ccp.id_catastro
  join av30_simulacion.cp_predio cp 
        on cp.id_conjunto_predios = ccp.id
  join av30_catastro.predio p
        on p.id_catastro = c.id
       and p.rol = cp.rol
  join av30_catastro.linea l
        on l.id_catastro = c.id
       and l.rol = p.rol
       and l.tipo_terreno = 1
  left join av30_proceso.param_compuesto dtp 
        on dtp.eac = c.eac
       and dtp.nombre = 'datos_terreno_predio'
       and dtp.activo = 1
  left join av30_proceso.param_compuesto dtl 
        on dtl.eac = c.eac
       and dtl.nombre = 'datos_terreno_linea'
       and dtl.activo = 1
  left join av30_proceso.param_compuesto vt
        on vt.eac = c.eac
       and vt.nombre = 'valor_terreno'
       and vt.activo = 1
  left join av30_param_terreno.datos_terreno_predio dp
        on dp.id_param = coalesce(dtp.id_ref, dtp.id)
       and dp.rol = l.rol
  left join av30_param_terreno.datos_terreno_linea dl
        on dl.id_param = coalesce(dtl.id_ref, dtl.id)
       and dl.rol = l.rol
       and dl.num_linea = l.num_linea
  left join av30_param_terreno.valor_terreno v
        on v.id_param = coalesce(vt.id_ref, vt.id)
       and v.cod_comuna = p.cod_comuna
       and v.cod_ah = coalesce(dl.cod_ah, dp.cod_ah)
 where ccp.id = 102
   and coalesce(v.valor, 0) = 0;

alter table av30_muestras.predios_sin_valor_terreno
  add primary key (rol);

update av30_muestras.muestra
   set bc_sin_valor_terreno_bak = bc_sin_valor_terreno,
       hijos_sin_valor_terreno_bak = hijos_sin_valor_terreno,
       sin_valor_terreno_bak = sin_valor_terreno,
       bc_sin_valor_terreno = 0,
       hijos_sin_valor_terreno = 0,
       sin_valor_terreno = 0;

update av30_muestras.muestra m
  join av30_muestras.predios_sin_valor_terreno s
        on s.rol = m.rol 
   set m.sin_valor_terreno = 1;

select m.sin_valor_terreno,
       m.sin_valor_terreno_bak,
       count(*)
  from av30_muestras.muestra m 
 group by 1, 2;

update av30_muestras.muestra m
  join av30_catastro.catastro c
        on c.eac = '19'
       and c.activo = 1
   set m.bc_sin_valor_terreno = 1
 where exists (
select 1
  from av30_catastro.predio p 
  join av30_catastro.bien_comun bc
        on bc.id_catastro = p.id_catastro
       and bc.rol_predio = p.rol
  join av30_catastro.predio b 
        on b.id_catastro = p.id_catastro
       and b.rol = bc.rol_bien_comun
       and b.tipo = 'BC'
  join av30_muestras.predios_sin_valor_terreno pst
        on pst.rol = b.rol
 where p.id_catastro = c.id
   and p.rol = m.rol
   and p.tiene_bien_comun = 1);

update av30_muestras.muestra m
  join av30_catastro.catastro c
        on c.eac = '19'
       and c.activo = 1
   set m.hijos_sin_valor_terreno = 1
 where exists (
select 1
  from av30_catastro.predio p 
  join av30_catastro.predio h
        on h.id_catastro = p.id_catastro
       and h.rol_padre = p.rol
       and h.tipo = 'PA'
  join av30_muestras.predios_sin_valor_terreno pst
        on pst.rol = h.rol
 where p.id_catastro = c.id
   and p.rol = m.rol
   and p.tipo = 'RP');

----
-- lo que sigue no se esta usando, parece muy lento...

update av30_muestras.muestra m
  join av30_catastro.catastro c
        on c.eac = '19'
       and c.activo = 1
   set m.bc_sin_valor_terreno = 1
 where exists (
select 1
  from av30_catastro.predio p 
  join av30_catastro.bien_comun bc
        on bc.id_catastro = p.id_catastro
       and bc.rol_predio = p.rol
  join av30_catastro.predio b 
        on b.id_catastro = p.id_catastro
       and b.rol = bc.rol_bien_comun
       and b.tipo = 'BC'
  join av30_catastro.linea l 
        on l.id_catastro = p.id_catastro
       and l.rol = b.rol
       and l.tipo_terreno = 1
  left join av30_proceso.param_compuesto dtp 
        on dtp.eac = '19'
       and dtp.nombre = 'datos_terreno_predio'
       and dtp.activo = 1
  left join av30_proceso.param_compuesto dtl 
        on dtl.eac = '19'
       and dtl.nombre = 'datos_terreno_linea'
       and dtl.activo = 1
  left join av30_proceso.param_compuesto vt
        on vt.eac = '19'
       and vt.nombre = 'valor_terreno'
       and vt.activo = 1
  left join av30_param_terreno.datos_terreno_predio dp
        on dp.id_param = coalesce(dtp.id_ref, dtp.id)
       and dp.rol = l.rol
  left join av30_param_terreno.datos_terreno_linea dl
        on dl.id_param = coalesce(dtl.id_ref, dtl.id)
       and dl.rol = l.rol
       and dl.num_linea = l.num_linea
  left join av30_param_terreno.valor_terreno v
        on v.id_param = coalesce(vt.id_ref, vt.id)
       and v.cod_comuna = p.cod_comuna
       and v.cod_ah = coalesce(dl.cod_ah, dp.cod_ah)
 where p.id_catastro = c.id
   and p.rol = m.rol
   and p.tiene_bien_comun = 1
   and v.valor is null);

insert into av30_simulacion.cp_conjunto_predios(id_catastro, descripcion)
select c.id,
       'muestras con BCs e hijos (01-dic-2025), con valor terreno'
  from av30_catastro.catastro c
 where c.eac = '19'
   and c.activo = 1;

insert into av30_simulacion.cp_predio(id_conjunto_predios, rol)
select ?, -- muestras con BCs e hijos, con valor terreno
       cp.rol
  from av30_simulacion.cp_predio cp
  left join av30_muestras.muestra m
        on m.rol = cp.rol
       and m.sin_valor_terreno + m.bc_sin_valor_terreno + m.hijos_sin_valor_terreno > 0 
 where cp.id_conjunto_predios = 102 -- muestras con BCs e hijos
   and m.rol is null;
