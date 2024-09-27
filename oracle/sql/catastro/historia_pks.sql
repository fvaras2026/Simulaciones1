create or replace package avl_catastro.historia_catastro as
    function select_predios(p_fecha date, p_rol varchar2) return sys_refcursor;
end historia_catastro;
/
