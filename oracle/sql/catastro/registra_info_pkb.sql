create or replace package body avl_catastro.registra_info_pkg as

procedure registra_superficie_construccion is
begin
    merge into avl_catastro.predio p
    using (
        select l.rol_cnp,
               sum(l.superficie) superficie
          from avl_catastro.linea l
         where l.tipo_construccion = 1
           and exists(select 1
                        from admin.bbrr_predio_eac ps
                       where ps.rol = l.rol_cnp)
        group by l.rol_cnp
    ) t on (p.rol_cnp = t.rol_cnp)
     when matched then update
      set p.superficie_construccion = t.superficie;
end registra_superficie_construccion;

procedure registra_superficie_hijos is
begin
    -- padre.superficie_hijos = sum(hijo.superficie)
    merge into avl_catastro.predio p
    using (
        select h.rol_cnp_padre as rol_cnp,
               sum(h.superficie) as superficie
          from avl_catastro.predio p
          join avl_catastro.predio h 
                on h.es_predio_hijo = 1 
               and h.rol_cnp_padre = p.rol_cnp
         where p.es_predio_padre = 1
           and exists(select 1
                        from admin.bbrr_predio_eac ps
                       where ps.rol = p.rol_cnp)
         group by h.rol_cnp_padre
    ) s on (p.rol_cnp = s.rol_cnp)
     when matched then update
      set p.superficie_hijos = s.superficie;

    -- hijo.superficie_hijos = padre.superficie_hijos
    merge into avl_catastro.predio h
    using (
        select p.rol_cnp,
               p.superficie_hijos
          from avl_catastro.predio p
         where p.es_predio_padre = 1
           and exists(select 1
                        from admin.bbrr_predio_eac ps
                       where ps.rol = p.rol_cnp)
    ) s on (h.rol_cnp_padre = s.rol_cnp)
     when matched then update
      set h.superficie_hijos = s.superficie_hijos
    where h.es_predio_hijo = 1;
end registra_superficie_hijos;

procedure registra_superficie_terreno is
begin
    merge into avl_catastro.predio p
    using (
        select l.rol_cnp,
               sum(l.superficie) superficie
          from avl_catastro.linea l
         where l.tipo_terreno = 1
           and exists(select 1
                        from admin.bbrr_predio_eac ps
                       where ps.rol = l.rol_cnp)
        group by l.rol_cnp
    ) t on (p.rol_cnp = t.rol_cnp)
     when matched then update
      set p.superficie_terreno = t.superficie;
end registra_superficie_terreno;

end registra_info_pkg;
/
