create or replace package avl_catastro.predio_pkg as
    
    function select_predio(p_rol varchar2, p_fecha date) return avl_catastro.predio@rowtype;

    function select_predio_as_cursor(p_rol varchar2, p_fecha date) return sys_refcursor;

    procedure update_predio();

    procedure update_retroactivo_predio();

end predio_pkg;
/
