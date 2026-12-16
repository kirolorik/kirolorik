-- Proyecto: Kirolorik
-- Archivo: docs/migraciones/2026-12-16_endurecer_funciones.sql
-- Versión: v1.00
-- Fecha: 2026-12-16
-- Explicación: avisos del asesor de seguridad de Supabase (mínimos de apps, capa 1).
--   1. anunciante_del_usuario(uuid): solo la usan políticas de `authenticated`; se quita el EXECUTE a los visitantes (anon).
--   2. trg_colocaciones_tipo(): es una función de disparador, no tiene que poder llamarse desde la API; se quita a anon y a authenticated.
--      (un disparador no comprueba EXECUTE al dispararse, solo al crearlo).
--   3. trg_actualizado(): se fija el search_path.
--   No se toca la vista banners_publicos: es SECURITY DEFINER a propósito (la lee el visitante sin acceso a las tablas de base)
--   y solo expone campos públicos de banners activos, confirmados y en fechas.
-- Si el editor de Supabase pregunta por RLS, responder «Run without RLS».

BEGIN;

REVOKE EXECUTE ON FUNCTION public.anunciante_del_usuario(uuid) FROM PUBLIC, anon;
GRANT  EXECUTE ON FUNCTION public.anunciante_del_usuario(uuid) TO authenticated;

REVOKE EXECUTE ON FUNCTION public.trg_colocaciones_tipo() FROM PUBLIC, anon, authenticated;

ALTER FUNCTION public.trg_actualizado() SET search_path = public;

COMMIT;

-- Reversión (ejecutar solo si algo va mal):
-- BEGIN;
-- GRANT EXECUTE ON FUNCTION public.anunciante_del_usuario(uuid) TO PUBLIC, anon, authenticated;
-- GRANT EXECUTE ON FUNCTION public.trg_colocaciones_tipo() TO PUBLIC, anon, authenticated;
-- ALTER FUNCTION public.trg_actualizado() RESET search_path;
-- COMMIT;
