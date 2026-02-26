select count(*)
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id 
  join avaluo30.predio pr
        on pr.rol = p.rol_actual 
 where c.id = 26;

select pr.rol
  from avaluo30.predio pr
  join av30_catastro.catastro c
        on c.id = 26
  left join av30_catastro.predio p
        on p.id_catastro = c.id 
       and p.rol_actual = pr.rol
 where p.rol is null;

create table avaluo30.predio_giovanni_260226 (
    rol varchar(15) not null,
    comuna varchar(5),
    manzana varchar(5),
    predio varchar(5),
    rut int not null,
    dv varchar(1),
    derechos decimal(5,2),
    fojas varchar(20),
    numero varchar(20),
    ano_ins varchar(20),
    fecha_ins varchar(20),
    primary key (rol, rut)
);

load data infile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/giovanni_260226_2.csv'
into table avaluo30.predio_giovanni_260226
character set utf8
fields terminated by ','
lines terminated by '\r\n'
ignore 1 rows 
(
    rol,
    @comuna,
    @manzana,
    @predio,
    rut,
    @dv,
    derechos,
    @fojas,
    @numero,
    @ano_ins,
    @fecha_ins
)
set comuna = lpad(@comuna, 5, '0'),
    manzana = lpad(@manzana, 5, '0'),
    predio = lpad(@predio, 5, '0'),
    dv = nullif(trim(@dv), ''),
    fojas = nullif(trim(@fojas), ''),
    numero = nullif(trim(@numero), ''),
    ano_ins = nullif(trim(@ano_ins), ''),
    fecha_ins = nullif(trim(@fecha_ins), '');

update avaluo30.predio p
  join (
select p.rol,
       count(*) cnt,
       sum(l.superficie) superficie
  from av30_catastro.catastro c
  join av30_catastro.predio p
        on p.id_catastro = c.id 
  join avaluo30.predio pr
        on pr.rol = p.rol_actual 
  join av30_catastro.linea l
        on l.id_catastro = c.id 
       and l.rol = p.rol
       and l.tipo_construccion = 1
       and l.cod_clase not in ('P', 'OP', 'W')
 where c.id = 26
 group by 1) t on t.rol = p.rol 
   set p.num_lineas = t.cnt,
       p.superficie_construccion = t.superficie;
