create or replace package body avl_catastro.cat_historia as

function select_predios(p_fecha date, p_rol varchar2)
  return sys_refcursor
as
    l_ano integer;
    c sys_refcursor;
begin
    l_ano := extract(year from p_fecha);
    open c for
    select rol_cnp,
           fecha_creacion,
           coalesce(fecha_historia, fecha_modificacion),
           semestre_vigencia_desde,
           semestre_vigencia_hasta,
           coalesce(superficie_h, superficie),
           coalesce(avaluo_terreno_h, avaluo_terreno),
           coalesce(avaluo_construccion_h, avaluo_construccion),
           coalesce(avaluo_total_h, avaluo_total)
      from (
    select row_number() over (
            partition by p.rol_cnp
            order by h.fecha_historia
           ) rn,
           p.rol_cnp,
           p.fecha_creacion,
           p.fecha_modificacion,
           p.semestre_vigencia_desde,
           p.semestre_vigencia_hasta,
           h.fecha_historia,
           h.superficie superficie_h,
           p.superficie,
           h.avaluo_terreno avaluo_terreno_h,
           p.avaluo_terreno,
           h.avaluo_construccion avaluo_construccion_h,
           p.avaluo_construccion,
           h.avaluo_total avaluo_total_h,
           p.avaluo_total
      from avl_catastro.predio p
      left join avl_catastro.predio_historia h
            on h.rol_cnp = p.rol_cnp
           and h.fecha_historia > p_fecha
     where p.rol_cnp = p_rol
       and (p.semestre_vigencia_desde is null or trunc(p.semestre_vigencia_desde / 10) <= l_ano)
       and (p.semestre_vigencia_hasta is null or l_ano < trunc(p.semestre_vigencia_hasta / 10))
    ) t
    where rn = 1;

    return c;
end select_predios;

end cat_historia;
/
