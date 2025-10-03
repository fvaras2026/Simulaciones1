insert into av30_catastro_ext.piso_maximo(
       id_catastro,
       rol,
       piso_maximo_propio
)
select p.id_catastro,
       p.rol,
       max(l.numero_piso) num_pisos
  from av30_catastro.predio p
  join av30_catastro.linea l
        on l.id_catastro = p.id_catastro
       and l.rol = p.rol
       and l.tipo_construccion = 1
       and coalesce(l.cod_condicion, '_') not in ('SB', 'SC')
       and l.numero_piso <= 75
 where p.id_catastro = 12
 group by 1, 2;

insert into av30_catastro_ext.bien_comun(
       id_catastro,
       rol,
       tipo
) 
select b.id_catastro,
       b.rol,
       'B'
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
       'A'
  from av30_catastro.predio b
  left join av30_catastro_ext.bien_comun b0
        on b0.id_catastro = b.id_catastro
       and b0.rol = b.rol
 where b.id_catastro = 12
   and b.tipo = 'BC'
   and b0.rol is null;

update av30_catastro_ext.bien_comun
   set clase = 'C'
 where id_catastro = 12
   and tipo = 'B';

update av30_catastro_ext.bien_comun b
   set b.clase = 'E'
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
   set b.clase = 'C'
 where b.id_catastro = 12
   and b.tipo = 'A'
   and b.clase is null;

-- ya tenemos los bienes comunes caracterizados, ahora hay que manejar el piso_maximo de las unidades,
-- tal vez no se requiere mas datos, solo los joins apropiados al consultar, revisar si es asi
