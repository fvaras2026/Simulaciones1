create table av30_muestras.tipo_predio_ah as
select p.tipo,
       l.cod_comuna_cnp cod_comuna,
       coalesce(l.cod_ah, '_') cod_ah,
       count(*) as cnt
  from av30_proceso.proceso s
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l 
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
 where s.simulacion = 0
 group by 1, 2, 3;

alter table av30_muestras.tipo_predio_ah
  add primary key (cod_comuna, cod_ah, tipo);

-- areas homogeneas a descartar
create table av30_muestras.ah_descartada(
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    descripcion varchar(100),
    piso_desde int,
    piso_hasta int,
    factor decimal(10,3),
    num_predios_bc int,
    num_predios_otros int,
    primary key (cod_comuna, cod_ah)
);

insert into av30_muestras.ah_descartada (
       cod_comuna,
       cod_ah,
       descripcion,
       piso_desde,
       piso_hasta,
       factor)
select f.cod_comuna,
       f.cod_ah,
       'AH con factor altura < 1',
       f.piso_desde,
       f.piso_hasta,
       f.factor
  from av30_proceso.proceso s
  join av30_param_terreno.factor_altura f
        on f.id_param = 19
       and f.factor < 1
 where s.simulacion = 0
 order by 1, 2;

insert into av30_muestras.ah_descartada (
       cod_comuna,
       cod_ah,
       descripcion)
select t1.cod_comuna,
       t1.cod_ah,
       'AH con BCs y nada mas'
  from av30_muestras.tipo_predio_ah t1
  left join av30_muestras.ah_descartada ah 
        on ah.cod_comuna = t1.cod_comuna 
       and ah.cod_ah = t1.cod_ah 
 where t1.cod_ah <> '_'
   and ah.cod_ah is null
   and not exists (
select 1
  from av30_muestras.tipo_predio_ah t2
 where t2.cod_comuna = t1.cod_comuna
   and t2.cod_ah = t1.cod_ah
   and t2.tipo <> 'BC')
 order by 1, 2;

update av30_muestras.ah_descartada ah
   set num_predios_bc = (
       select count(*)
         from av30_proceso.proceso s 
         join av30_catastro.predio p 
               on p.id_catastro = s.id_catastro 
              and p.cod_comuna = ah.cod_comuna 
              and p.tipo = 'BC'
		 join av30_catastro.linea l 
               on l.id_catastro = s.id_catastro 
              and l.rol = p.rol 
              and l.tipo_terreno = 1
              and l.cod_ah = ah.cod_ah
		where s.simulacion = 0
   );

update av30_muestras.ah_descartada ah
   set num_predios_otros = (
       select count(*)
         from av30_proceso.proceso s 
         join av30_catastro.predio p 
               on p.id_catastro = s.id_catastro 
              and p.cod_comuna = ah.cod_comuna 
              and p.tipo <> 'BC'
		 join av30_catastro.linea l 
               on l.id_catastro = s.id_catastro 
              and l.rol = p.rol 
              and l.tipo_terreno = 1
              and l.cod_ah = ah.cod_ah
		where s.simulacion = 0
   );

-- falta algo aca, lo que sigue no elimina nada...
-- corrige error por comuna vs comuna_cnp
delete
  from av30_muestras.ah_descartada
 where descripcion = 'AH con BCs y nada mas'
   and num_predios_otros > 0;

-- predios descartados
create table av30_muestras.predio_descartado(
    rol varchar(15) not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    tipo varchar(5) not null,
    descripcion varchar(100),
    grupo varchar(20), -- pisos < 3, AH descartada, valido
    primary key (rol)
);

create table avaluo30.predio_descartado as
select distinct
       d.cod_comuna,
       d.cod_ah,
       p.rol,
       p.tipo
  from avaluo30.ah_descartada_opt_coef_pisos d
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.cod_comuna = d.cod_comuna
  join av30_catastro.linea l 
        on l.id_catastro = p.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
       and l.cod_ah = d.cod_ah;

alter table avaluo30.predio_descartado
  add primary key (rol);

-- completamos con padres
insert into  avaluo30.predio_descartado (
       cod_comuna,
       cod_ah,
       rol,
       tipo
)
select distinct
       p.cod_comuna,
       d.cod_ah,
       p.rol,
       p.tipo
  from avaluo30.predio_descartado d
  join av30_catastro.predio h
        on h.id_catastro = 12
       and h.rol = d.rol
  join av30_catastro.predio p
        on p.id_catastro = h.id_catastro 
       and p.tipo = 'RP'
       and p.rol = h.rol_padre
  left join avaluo30.predio_descartado dp
        on dp.rol = p.rol
 where d.tipo = 'PA'
   and dp.rol is null; 

-- completamos con copropiedades
insert into  avaluo30.predio_descartado (
       cod_comuna,
       cod_ah,
       rol,
       tipo
)
select distinct
       p.cod_comuna,
       d.cod_ah,
       p.rol,
       p.tipo
  from avaluo30.predio_descartado d
  join av30_catastro.bien_comun bc 
        on bc.id_catastro = 12
       and bc.rol_bien_comun = d.rol 
  join av30_catastro.predio p 
        on p.id_catastro = 12
       and p.rol = bc.rol_predio
       and p.tipo in ('RI', 'RP')
  left join avaluo30.predio_descartado dp 
        on dp.rol = p.rol
 where d.tipo = 'BC'
   and dp.rol is null; 

-- muestras

create table av30_muestras.muestra (
    rol varchar(15) not null,
    tipo_muestra varchar(1) not null,
    valor decimal(20,4) not null,
    grupo varchar(20), -- pisos <= 2, AH descartada, valido
    descripcion varchar(100),
    primary key (rol)
);

load data infile '/Users/Shared/muestras.csv'
into table av30_muestras.muestra
character set latin1
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol,
    tipo_muestra,
    valor
);

update av30_muestras.muestra m
  join av30_catastro.predio p
        on p.id_catastro = 12
       and p.rol = m.rol
       and coalesce(p.piso_maximo, 1) < 3
   set m.grupo = 'pisos < 3'; 

update av30_muestras.muestra m
  join avaluo30.predio_descartado p
        on p.rol = m.rol
   set m.grupo = 'AH descartada'    
 where m.grupo is null;

update av30_muestras.muestra m
   set m.grupo = 'muestra valida'    
 where m.grupo is null;

select rol,
       grupo
  from av30_muestras.muestra
 order by rol
  into outfile '/Users/Shared/muestras_clasificadas.csv' 
fields terminated by ';' 
 lines terminated by '\n';

insert into av30_simulacion.cp_conjunto_predios (descripcion) values ('optimizacion factor pisos muestras validas 06/08/2025');
insert into av30_simulacion.cp_conjunto_predios (descripcion) values ('optimizacion factor pisos muestras AH descartadas 06/08/2025');

insert into av30_simulacion.cp_predio (
       id_conjunto_predios,
       rol
)
select 149, 
       rol
  from av30_muestras.muestra
 where grupo = 'muestra valida';

insert into av30_simulacion.cp_predio (
       id_conjunto_predios,
       rol
)
select 150, 
       rol
  from av30_muestras.muestra
 where grupo = 'AH descartada';
