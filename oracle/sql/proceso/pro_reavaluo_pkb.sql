create or replace package body avl_proceso.pro_reavaluo as

procedure insert_proceso(
    p_ano integer,
    p_cod_serie varchar2
) is
begin
    insert into avl_proceso.proceso(tipo, id_reavaluo)
    select 'simulacion', r.id
      from avl_eac.reavaluo r
     where r.ano = p_ano
       and r.cod_serie = p_cod_serie;
end;

end pro_reavaluo;
/
