insert into av30_catastro_ext.piso_maximo(
       id_catastro,
       rol,
       tipo,
       tiene_bien_comun,
       num_lineas_terreno,
       piso_maximo_propio
)
select p.id_catastro,
       p.rol,
       p.tipo,
       p.tiene_bien_comun,
       coalesce(sum(case when l.tipo_terreno then 1 else 0 end), 0),
       coalesce(max(case when l.tipo_construccion = 1 
                          and coalesce(l.cod_condicion, '_') not in ('SB', 'PZ')
                         then l.numero_piso 
                         else 0 end
                   ), 0)
  from av30_catastro.predio p
  left join av30_catastro.linea l
        on l.id_catastro = p.id_catastro
       and l.rol = p.rol
 where p.id_catastro = 26
 group by 1, 2, 3, 4;

update av30_catastro_ext.piso_maximo u
  join (select p.rol, 
               max(pm.piso_maximo_propio) piso_maximo
          from av30_catastro.predio p 
          join av30_catastro.bien_comun bc 
            on bc.id_catastro = p.id_catastro 
           and bc.rol_predio = p.rol 
          join av30_catastro.predio b 
                on b.id_catastro = p.id_catastro
               and b.rol = bc.rol_bien_comun 
               and b.tipo = 'BC'
          join av30_catastro_ext.piso_maximo pm
                on pm.id_catastro = p.id_catastro 
               and pm.rol = b.rol 
         where p.id_catastro = 26
           and p.tiene_bien_comun = 1
         group by 1
        ) m on m.rol = u.rol
   set u.piso_maximo_bc = m.piso_maximo
 where u.id_catastro = 26
   and u.tiene_bien_comun = 1
   and u.piso_maximo_bc is null; 

update av30_catastro_ext.piso_maximo p
  join (select p.rol, 
               max(pm.piso_maximo_propio) piso_maximo
          from av30_catastro.predio p 
          join av30_catastro.predio h 
                on h.id_catastro = p.id_catastro
               and h.rol_padre = p.rol
               and h.tipo = 'PA'
          join av30_catastro_ext.piso_maximo pm
                on pm.id_catastro = p.id_catastro 
               and pm.rol = h.rol 
         where p.id_catastro = 26
           and p.tipo = 'RP'
         group by 1
        ) m on m.rol = p.rol
   set p.piso_maximo_propio = m.piso_maximo
 where p.id_catastro = 26
   and p.tipo = 'RP';

-- viejo:

-- se completa piso_maximo con predios que no tienen terreno ni construccion (por ejemplo, padres)
-- (innecesario ahora que cambie el join con lineas por un left join, en el query anterior)
insert into av30_catastro_ext.piso_maximo(
       id_catastro,
       rol,
       num_lineas_terreno,
       piso_maximo_propio
)
select p.id_catastro,
       p.rol,
       0,
       0
  from av30_catastro.catastro c
  join av30_catastro.predio p 
        on p.id_catastro = c.id 
  left join av30_catastro_ext.piso_maximo p0 
        on p0.id_catastro = c.id 
       and p0.rol = p.rol
 where c.id = 26
   and p0.rol is null;

insert into av30_catastro_ext.bien_comun(
       id_catastro,
       rol,
       tipo
) 
select b.id_catastro,
       b.rol,
       'B' -- bienes comunes en que hay alguna unidad asociada con terreno
  from av30_catastro.predio b
 where b.id_catastro = 12
   and b.tipo = 'BC'
   and exists (
select 1
  from av30_catastro.bien_comun bc
  join av30_catastro.predio p
        on p.id_catastro = bc.id_catastro
       and p.rol = bc.rol_predio
       and p.tiene_bien_comun = 1
  join av30_catastro.linea l
        on l.id_catastro = bc.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where bc.id_catastro = b.id_catastro
   and bc.rol_bien_comun = b.rol);

insert into av30_catastro_ext.bien_comun(
       id_catastro,
       rol,
       tipo
) 
select b.id_catastro,
       b.rol,
       'A' -- resto de bienes comunes, es decir, sin unidades con terreno
  from av30_catastro.predio b
  left join av30_catastro_ext.bien_comun b0
        on b0.id_catastro = b.id_catastro
       and b0.rol = b.rol
 where b.id_catastro = 12
   and b.tipo = 'BC'
   and b0.rol is null;

update av30_catastro_ext.bien_comun
   set clase = 'C' -- casa
 where id_catastro = 12
   and tipo = 'B';

update av30_catastro_ext.bien_comun b
   set b.clase = 'E' -- edificio
 where b.id_catastro = 12
   and b.tipo = 'A'
   and exists (
select 1
  from av30_catastro.linea l
 where l.id_catastro = b.id_catastro
   and l.rol = b.rol
   and l.tipo_construccion = 1
   and coalesce(l.cod_condicion, '_') not in ('SB', 'SC')
   and l.numero_piso between 3 and 75
);

update av30_catastro_ext.bien_comun b
   set b.clase = 'C' -- casa
 where b.id_catastro = 12
   and b.tipo = 'A'
   and b.clase is null;

-- set piso maximo para departamentos
update av30_catastro_ext.piso_maximo u
  join (select p.rol, 
               max(pm.piso_maximo) piso_maximo
          from av30_catastro.predio p 
          join av30_catastro.bien_comun bc 
            on bc.id_catastro = p.id_catastro 
           and bc.rol_predio = p.rol 
          join av30_catastro.predio b 
                on b.id_catastro = p.id_catastro
               and b.rol = bc.rol_bien_comun 
               and b.tipo = 'BC'
          join av30_catastro_ext.bien_comun ebc
                on ebc.id_catastro = p.id_catastro 
               and ebc.rol = b.rol
               and ebc.clase = 'E' -- edificio
          join av30_catastro_ext.piso_maximo pm
                on pm.id_catastro = p.id_catastro 
               and pm.rol = b.rol 
         where p.id_catastro = 12
           and p.tiene_bien_comun = 1
         group by 1
        ) m on m.rol = u.rol
   set u.piso_maximo_bc = m.piso_maximo
 where u.id_catastro = 12
   and u.piso_maximo_bc is null; 

-- para comprobar que factor_altura con id_param = 19 es el usado en catastro
select sum(case when coalesce(l.factor_altura, 1) = coalesce(fa.factor, 1) then 1 else 0 end) count_iguales,
       sum(case when coalesce(l.factor_altura, 1) = coalesce(fa.factor, 1) then 0 else 1 end) count_distintos
  from av30_catastro.predio p
  join av30_catastro.linea l
        on l.id_catastro = 12 
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_param_terreno.factor_altura fa 
        on fa.id_param = 19
       and fa.cod_comuna = p.cod_comuna 
       and fa.cod_ah = l.cod_ah 
       and fa.piso_desde <= coalesce(p.piso_maximo_bak, 0) 
       and (fa.piso_hasta is null or coalesce(p.piso_maximo_bak, 0) <= fa.piso_hasta)
 where p.id_catastro = 12;

-- diferencias en FA
insert into av30_catastro_ext.dif_factor_altura (
    id_catastro,
    rol,
    num_linea,
    piso_maximo_catastro,
    piso_maximo_calculado,
    factor_altura_catastro,
    factor_altura_calculado
)
select l.id_catastro,
       l.rol,
       l.num_linea,
       p.piso_maximo_bak,
       pm.piso_maximo,
       l.factor_altura,
       fa.factor
  from av30_catastro.predio p
  join av30_catastro.linea l
        on l.id_catastro = 12 
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = 12
       and pm.rol = p.rol 
  join av30_param_terreno.factor_altura fa 
        on fa.id_param = 19
       and fa.cod_comuna = p.cod_comuna 
       and fa.cod_ah = l.cod_ah 
       and fa.piso_desde <= coalesce(pm.piso_maximo, 0) 
       and (fa.piso_hasta is null or coalesce(pm.piso_maximo, 0) <= fa.piso_hasta)
 where p.id_catastro = 12
   and coalesce(l.factor_altura, 1) <> coalesce(fa.factor, 1);

update av30_catastro_ext.dif_factor_altura d
  join av30_catastro.predio p
        on p.id_catastro = d.id_catastro 
       and p.rol = d.rol 
   set d.tipo_predio = p.tipo,
       d.tiene_bien_comun = p.tiene_bien_comun
 where d.id_catastro = 12;

update av30_catastro_ext.dif_factor_altura d
  join av30_catastro_ext.bien_comun bc
        on bc.id_catastro = d.id_catastro 
       and bc.rol = d.rol 
   set d.tipo_predio_ab = bc.tipo,
       d.tipo_predio_ce = bc.clase
 where d.id_catastro = 12;

-- se completa dif_factor_altura con predios impactados por el cambio en sus BC
insert into av30_catastro_ext.dif_factor_altura (
       id_catastro,
       rol,
       num_linea,
       tipo_predio,
       tiene_bien_comun,
       rol_bc_asociado
)
select d.id_catastro,
       p.rol,
       0 num_linea,
       p.tipo,
       p.tiene_bien_comun,
       d.rol rol_bc_asociado
  from av30_catastro_ext.dif_factor_altura d
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = d.id_catastro 
       and bc.rol_bien_comun = d.rol
  join av30_catastro.predio p
        on p.id_catastro = d.id_catastro 
       and p.rol = bc.rol_predio 
       and p.tiene_bien_comun = 1
  left join av30_catastro_ext.dif_factor_altura d0
        on d0.id_catastro = d.id_catastro
       and d0.rol = p.rol 
 where d.id_catastro = 12
   and d.tipo_predio_ce = 'E'
   and d0.rol is null;

select d.rol,
       case d.tipo_predio
           when 'BC' then 'bien comun'
           when 'RI' then 'individual'
       end tipo_predio,
       coalesce(d.tiene_bien_comun, 0) tiene_bien_comun,
       coalesce(d.tipo_predio_ab, b.tipo_predio_ab, '') tipo_predio_ab,
       case coalesce(d.tipo_predio_ce, b.tipo_predio_ce)
           when 'C' then 'casa'
           when 'E' then 'edificio'
           else ''
       end tipo_predio_ce,
       coalesce(d.rol_bc_asociado, '') rol_bc_asociado,
       coalesce(d.piso_maximo_catastro, b.piso_maximo_catastro, '') piso_maximo_catastro,
       coalesce(d.piso_maximo_calculado, b.piso_maximo_calculado, '') piso_maximo_calculado,
       coalesce(d.factor_altura_catastro, b.factor_altura_catastro, '') factor_altura_catastro,
       coalesce(d.factor_altura_calculado, b.factor_altura_calculado, '') factor_altura_calculado
  from av30_catastro_ext.dif_factor_altura d
  left join av30_catastro_ext.dif_factor_altura b
        on b.id_catastro = d.id_catastro 
       and b.rol = d.rol_bc_asociado 
 order by 1
  into outfile 'E:/mysql-8.0.43-winx64/load/dif_factor_altura.csv' 
fields terminated by ';' 
 lines terminated by '\n';

-- 22/10/2025:

insert into av30_catastro_ext.dif_factor_altura (
       id_catastro,
       rol,
       num_linea,
       tipo_predio,
       tiene_bien_comun,
       piso_maximo_catastro,
       piso_maximo_calculado,
       factor_altura_catastro,
       factor_altura_calculado
)
select l.id_catastro,
       l.rol,
       l.num_linea,
       p.tipo,
       p.tiene_bien_comun,
       p.piso_maximo,
       pm.piso_maximo,
       l.factor_altura,
       fa.factor
  from av30_catastro.predio p
  join av30_catastro.linea l
        on l.id_catastro = p.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = p.id_catastro
       and pm.rol = p.rol 
  join av30_param_terreno.factor_altura fa 
        on fa.id_param = 19
       and fa.cod_comuna = p.cod_comuna 
       and fa.cod_ah = l.cod_ah 
       and fa.piso_desde <= coalesce(pm.piso_maximo, 0) 
       and (fa.piso_hasta is null or coalesce(pm.piso_maximo, 0) <= fa.piso_hasta)
 where p.id_catastro = 13
   and coalesce(l.factor_altura, 1) <> coalesce(fa.factor, 1);

update av30_catastro_ext.dif_factor_altura d
  join av30_catastro_ext.bien_comun bc
        on bc.id_catastro = d.id_catastro 
       and bc.rol = d.rol 
   set d.tipo_predio_ab = bc.tipo,
       d.tipo_predio_ce = bc.clase
 where d.id_catastro = 13;

-- se completa dif_factor_altura con predios impactados por el cambio en sus BC
insert into av30_catastro_ext.dif_factor_altura (
       id_catastro,
       rol,
       num_linea,
       tipo_predio,
       tiene_bien_comun,
       rol_bc_asociado
)
select d.id_catastro,
       p.rol,
       0 num_linea,
       p.tipo,
       p.tiene_bien_comun,
       d.rol rol_bc_asociado
  from av30_catastro_ext.dif_factor_altura d
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = d.id_catastro 
       and bc.rol_bien_comun = d.rol
  join av30_catastro.predio p
        on p.id_catastro = d.id_catastro 
       and p.rol = bc.rol_predio 
       and p.tiene_bien_comun = 1
  left join av30_catastro_ext.dif_factor_altura d0
        on d0.id_catastro = d.id_catastro
       and d0.rol = p.rol 
 where d.id_catastro = 13
   and d.tipo_predio_ce = 'E'
   and d0.rol is null;
