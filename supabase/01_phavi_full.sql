-- PHAVI Digital : structure complète copiée de l'ancienne base (sckssczgeqfpmlsjwevu) le 2026-12-06

-- ===== tables =====
create sequence if not exists public.backup_operations_id_seq;
create table public.backup_operations (id bigint default nextval('backup_operations_id_seq'::regclass) not null, table_name text not null, data jsonb not null, sauvegarde_le timestamp with time zone default now() not null);
create table public.caleb_mouvements (id uuid default gen_random_uuid() not null, created_at timestamp with time zone default now() not null, date date default CURRENT_DATE not null, type text not null, montant numeric(18,0) not null, montant_recu numeric(18,0), statut text default 'OK'::text not null, beneficiaire text, beneficiaire_tel text, transaction_id uuid, note text, saisi_par text, confirme_par text, confirme_le timestamp with time zone);
create table public.comptes (id uuid default gen_random_uuid() not null, created_at timestamp with time zone default now() not null, nom text not null, type text default 'Banque'::text not null, solde_depart numeric(18,0) default 0 not null, actif boolean default true not null, valide boolean default true not null, solde_propose numeric(18,0), propose_par text, valide_par text, valide_le timestamp with time zone, proprietaire_id uuid);
create table public.journal_validations (id uuid default gen_random_uuid() not null, created_at timestamp with time zone default now() not null, decision text not null, kind text not null, libelle text not null, montant numeric(18,0), saisi_par text, decide_par text not null, decide_par_id uuid default auth.uid());
create table public.mouvements (id uuid default gen_random_uuid() not null, created_at timestamp with time zone default now() not null, date date default CURRENT_DATE not null, type text not null, compte_de uuid, compte_vers uuid, montant numeric(18,0) not null, frais numeric(18,0) default 0 not null, note text, saisi_par text, statut text default 'OK'::text not null, valide_par text, valide_le timestamp with time zone, transaction_id uuid);
create table public.paiements_agents (id uuid default gen_random_uuid() not null, created_at timestamp with time zone default now() not null, date date default CURRENT_DATE not null, agent_id uuid not null, agent_nom text not null, montant_aed numeric(14,2) not null, nb_transactions integer default 0 not null, paye_par text, note text);
create table public.profiles (id uuid not null, created_at timestamp with time zone default now() not null, nom text not null, email text, role text default 'AGENT'::text not null, pays text default 'Dubaï'::text, statut text default 'en_attente'::text not null, can_edit boolean default false not null, super_admin boolean default false not null, journal_vu_le timestamp with time zone);
create table public.transactions (id uuid default gen_random_uuid() not null, created_at timestamp with time zone default now() not null, date date default CURRENT_DATE not null, agent_id uuid not null, agent_nom text not null, client text not null, client_tel text, beneficiaire text not null, beneficiaire_tel text, mode_reception text, montant_aed numeric(14,2) not null, frais_aed numeric(14,2) default 0 not null, taux_aed_usd numeric(10,4) default 3.66 not null, taux_usd_bif numeric(14,2) not null, montant_usd numeric(14,2) generated always as (round((montant_aed / taux_aed_usd), 2)) stored, montant_bif numeric(18,0) not null, statut text default 'EN_ATTENTE'::text not null, valide_par text, valide_le timestamp with time zone, note text, methode_envoi text, frais_envoi_aed numeric(14,2) default 0 not null, versement_id uuid, gain_paiement_id uuid, paye_depuis uuid, frais_paiement_bif numeric(16,0) default 0 not null, frais_paiement_note text, frais_paiement_qui text default 'NOUS'::text not null, paye_par_id uuid);
create table public.ventes (id uuid default gen_random_uuid() not null, created_at timestamp with time zone default now() not null, date date default CURRENT_DATE not null, versement_id uuid not null, devise text not null, quantite numeric(16,2) not null, taux numeric(14,4) not null, mode_reception text, frais_bif numeric(16,0) default 0 not null, montant_bif numeric(18,0) generated always as (round((quantite * taux), 0)) stored, net_bif numeric(18,0) generated always as ((round((quantite * taux), 0) - frais_bif)) stored, note text, saisi_par text, compte_id uuid, compte_valide boolean default true not null, compte_valide_par text, compte_valide_le timestamp with time zone);
create table public.versements (id uuid default gen_random_uuid() not null, created_at timestamp with time zone default now() not null, date date default CURRENT_DATE not null, agent_id uuid not null, agent_nom text not null, montant_aed numeric(14,2) not null, moyen text, note text, statut text default 'ENVOYE'::text not null, confirme_par text, confirme_le timestamp with time zone, methode_envoi text, frais_envoi_aed numeric(14,2) default 0 not null, taux_vente numeric(14,2), taux_aed_usd numeric(10,4) default 3.66 not null, recu_montant numeric(16,2), recu_devise text, kenya_aed numeric(14,2), kenya_kes numeric(16,2), kenya_taux numeric(14,4), kenya_bif numeric(18,0), kenya_par text, kenya_le timestamp with time zone, kenya_bif_recu numeric(18,0));
alter sequence public.backup_operations_id_seq owned by public.backup_operations.id;

alter table public.backup_operations add constraint backup_operations_pkey PRIMARY KEY (id);
alter table public.caleb_mouvements add constraint caleb_mouvements_montant_check CHECK ((montant <> (0)::numeric));
alter table public.caleb_mouvements add constraint caleb_mouvements_pkey PRIMARY KEY (id);
alter table public.caleb_mouvements add constraint caleb_mouvements_statut_check CHECK ((statut = ANY (ARRAY['ATTENTE'::text, 'OK'::text])));
alter table public.caleb_mouvements add constraint caleb_mouvements_type_check CHECK ((type = ANY (ARRAY['NAOMIE'::text, 'BENEF'::text, 'AJUST'::text])));
alter table public.comptes add constraint comptes_nom_key UNIQUE (nom);
alter table public.comptes add constraint comptes_pkey PRIMARY KEY (id);
alter table public.journal_validations add constraint journal_validations_decision_check CHECK ((decision = ANY (ARRAY['VALIDE'::text, 'REFUSE'::text])));
alter table public.journal_validations add constraint journal_validations_pkey PRIMARY KEY (id);
alter table public.mouvements add constraint mouvements_comptes_check CHECK ((((type = 'TRANSFERT'::text) AND (compte_de IS NOT NULL) AND (compte_vers IS NOT NULL) AND (compte_de <> compte_vers)) OR ((type = 'ENTREE'::text) AND (compte_vers IS NOT NULL)) OR ((type = ANY (ARRAY['SORTIE'::text, 'VERS_TOTAL'::text])) AND (compte_de IS NOT NULL) AND (compte_vers IS NULL))));
alter table public.mouvements add constraint mouvements_frais_check CHECK ((frais >= (0)::numeric));
alter table public.mouvements add constraint mouvements_montant_check CHECK ((montant > (0)::numeric));
alter table public.mouvements add constraint mouvements_pkey PRIMARY KEY (id);
alter table public.mouvements add constraint mouvements_statut_check CHECK ((statut = ANY (ARRAY['ATTENTE'::text, 'OK'::text])));
alter table public.mouvements add constraint mouvements_type_check CHECK ((type = ANY (ARRAY['TRANSFERT'::text, 'ENTREE'::text, 'SORTIE'::text, 'VERS_TOTAL'::text])));
alter table public.paiements_agents add constraint paiements_agents_pkey PRIMARY KEY (id);
alter table public.profiles add constraint profiles_pkey PRIMARY KEY (id);
alter table public.profiles add constraint profiles_role_check CHECK ((role = ANY (ARRAY['ADMIN'::text, 'BUJA'::text, 'AGENT'::text, 'KENYA'::text])));
alter table public.profiles add constraint profiles_statut_check CHECK ((statut = ANY (ARRAY['en_attente'::text, 'actif'::text, 'inactif'::text])));
alter table public.transactions add constraint transactions_frais_aed_check CHECK ((frais_aed >= (0)::numeric));
alter table public.transactions add constraint transactions_frais_envoi_aed_check CHECK ((frais_envoi_aed >= (0)::numeric));
alter table public.transactions add constraint transactions_frais_paiement_bif_check CHECK ((frais_paiement_bif >= (0)::numeric));
alter table public.transactions add constraint transactions_frais_paiement_qui_check CHECK ((frais_paiement_qui = ANY (ARRAY['NOUS'::text, 'BENEF'::text])));
alter table public.transactions add constraint transactions_montant_aed_check CHECK ((montant_aed > (0)::numeric));
alter table public.transactions add constraint transactions_montant_bif_check CHECK ((montant_bif > (0)::numeric));
alter table public.transactions add constraint transactions_pkey PRIMARY KEY (id);
alter table public.transactions add constraint transactions_statut_check CHECK ((statut = ANY (ARRAY['EN_ATTENTE'::text, 'PAYEE'::text, 'ANNULEE'::text])));
alter table public.transactions add constraint transactions_taux_aed_usd_check CHECK ((taux_aed_usd > (0)::numeric));
alter table public.transactions add constraint transactions_taux_usd_bif_check CHECK ((taux_usd_bif > (0)::numeric));
alter table public.ventes add constraint ventes_frais_bif_check CHECK ((frais_bif >= (0)::numeric));
alter table public.ventes add constraint ventes_pkey PRIMARY KEY (id);
alter table public.ventes add constraint ventes_quantite_check CHECK ((quantite > (0)::numeric));
alter table public.ventes add constraint ventes_taux_check CHECK ((taux > (0)::numeric));
alter table public.versements add constraint versements_frais_envoi_aed_check CHECK ((frais_envoi_aed >= (0)::numeric));
alter table public.versements add constraint versements_montant_aed_check CHECK ((montant_aed > (0)::numeric));
alter table public.versements add constraint versements_pkey PRIMARY KEY (id);
alter table public.versements add constraint versements_recu_montant_check CHECK (((recu_montant IS NULL) OR (recu_montant > (0)::numeric)));
alter table public.versements add constraint versements_statut_check CHECK ((statut = ANY (ARRAY['ENVOYE'::text, 'KENYA'::text, 'RECU'::text])));
alter table public.versements add constraint versements_taux_vente_check CHECK (((taux_vente IS NULL) OR (taux_vente > (0)::numeric)));
alter table public.caleb_mouvements add constraint caleb_mouvements_transaction_id_fkey FOREIGN KEY (transaction_id) REFERENCES transactions(id) ON DELETE SET NULL;
alter table public.comptes add constraint comptes_proprietaire_id_fkey FOREIGN KEY (proprietaire_id) REFERENCES profiles(id);
alter table public.mouvements add constraint mouvements_compte_de_fkey FOREIGN KEY (compte_de) REFERENCES comptes(id) ON DELETE CASCADE;
alter table public.mouvements add constraint mouvements_compte_vers_fkey FOREIGN KEY (compte_vers) REFERENCES comptes(id) ON DELETE CASCADE;
alter table public.mouvements add constraint mouvements_transaction_id_fkey FOREIGN KEY (transaction_id) REFERENCES transactions(id) ON DELETE CASCADE;
alter table public.paiements_agents add constraint paiements_agents_agent_id_fkey FOREIGN KEY (agent_id) REFERENCES profiles(id) ON DELETE RESTRICT;
alter table public.profiles add constraint profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.transactions add constraint transactions_agent_id_fkey FOREIGN KEY (agent_id) REFERENCES profiles(id) ON DELETE RESTRICT;
alter table public.transactions add constraint transactions_gain_paiement_id_fkey FOREIGN KEY (gain_paiement_id) REFERENCES paiements_agents(id) ON DELETE SET NULL;
alter table public.transactions add constraint transactions_paye_depuis_fkey FOREIGN KEY (paye_depuis) REFERENCES comptes(id) ON DELETE SET NULL;
alter table public.transactions add constraint transactions_paye_par_id_fkey FOREIGN KEY (paye_par_id) REFERENCES profiles(id);
alter table public.transactions add constraint transactions_versement_id_fkey FOREIGN KEY (versement_id) REFERENCES versements(id) ON DELETE SET NULL;
alter table public.ventes add constraint ventes_compte_id_fkey FOREIGN KEY (compte_id) REFERENCES comptes(id) ON DELETE SET NULL;
alter table public.ventes add constraint ventes_versement_id_fkey FOREIGN KEY (versement_id) REFERENCES versements(id) ON DELETE CASCADE;
alter table public.versements add constraint versements_agent_id_fkey FOREIGN KEY (agent_id) REFERENCES profiles(id) ON DELETE RESTRICT;
CREATE INDEX caleb_mv_tx_idx ON public.caleb_mouvements USING btree (transaction_id);
CREATE INDEX mouvements_tx_idx ON public.mouvements USING btree (transaction_id);
CREATE INDEX transactions_agent_idx ON public.transactions USING btree (agent_id);
CREATE INDEX transactions_gain_idx ON public.transactions USING btree (gain_paiement_id);
CREATE INDEX transactions_statut_idx ON public.transactions USING btree (statut);
CREATE INDEX transactions_versement_idx ON public.transactions USING btree (versement_id);
CREATE INDEX ventes_versement_idx ON public.ventes USING btree (versement_id);
CREATE INDEX versements_agent_idx ON public.versements USING btree (agent_id);
alter table public.backup_operations enable row level security;
alter table public.caleb_mouvements enable row level security;
alter table public.comptes enable row level security;
alter table public.journal_validations enable row level security;
alter table public.mouvements enable row level security;
alter table public.paiements_agents enable row level security;
alter table public.profiles enable row level security;
alter table public.transactions enable row level security;
alter table public.ventes enable row level security;
alter table public.versements enable row level security;

-- ===== functions (helpers first: SQL bodies are checked at creation) =====
CREATE OR REPLACE FUNCTION public.my_role()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select role from public.profiles where id = auth.uid() and statut = 'actif'
$function$
;
CREATE OR REPLACE FUNCTION public.my_nom()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ select nom from profiles where id = auth.uid() $function$
;
CREATE OR REPLACE FUNCTION public.is_active_agent()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(public.my_role() = 'AGENT', false)
$function$
;
CREATE OR REPLACE FUNCTION public.is_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(public.my_role() = 'ADMIN', false)
$function$
;
CREATE OR REPLACE FUNCTION public.is_kenya()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(public.my_role() = 'KENYA', false)
$function$
;
CREATE OR REPLACE FUNCTION public.is_staff()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(public.my_role() in ('ADMIN','BUJA'), false)
$function$
;
CREATE OR REPLACE FUNCTION public.is_super()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((select super_admin from public.profiles where id = auth.uid() and statut = 'actif' and role = 'ADMIN'), false)
$function$
;
CREATE OR REPLACE FUNCTION public.owns_compte(cid uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select cid is not null and exists (select 1 from comptes where id = cid and proprietaire_id = auth.uid())
$function$
;
CREATE OR REPLACE FUNCTION public.vs_montant_attendu(v_id uuid, frais numeric)
 RETURNS numeric
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select round(sum(montant_aed + coalesce(frais_aed,0)) - coalesce(frais,0), 2)
    from transactions where versement_id = v_id and statut <> 'ANNULEE'
$function$
;
CREATE OR REPLACE FUNCTION public._reset_operations()
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare n_tx int; n_vs int; n_pa int;
begin
  insert into backup_operations(table_name, data) select 'transactions', to_jsonb(t) from transactions t;
  get diagnostics n_tx = row_count;
  insert into backup_operations(table_name, data) select 'versements', to_jsonb(v) from versements v;
  get diagnostics n_vs = row_count;
  insert into backup_operations(table_name, data) select 'paiements_agents', to_jsonb(p) from paiements_agents p;
  get diagnostics n_pa = row_count;
  insert into backup_operations(table_name, data) select 'ventes', to_jsonb(x) from ventes x;
  insert into backup_operations(table_name, data) select 'mouvements', to_jsonb(m) from mouvements m where m.transaction_id is not null;
  insert into backup_operations(table_name, data) select 'caleb_mouvements', to_jsonb(c) from caleb_mouvements c;
  perform set_config('phavi.split_fee','on',true);
  delete from caleb_mouvements where true;
  delete from mouvements where transaction_id is not null;
  delete from ventes where true;
  delete from transactions where true;
  delete from versements where true;
  delete from paiements_agents where true;
  perform set_config('phavi.split_fee','off',true);
  return json_build_object('transactions', n_tx, 'versements', n_vs, 'paiements', n_pa);
end $function$
;
CREATE OR REPLACE FUNCTION public.admin_confirm_user(target uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$
begin
  if not public.is_super() then raise exception 'Réservé au super administrateur'; end if;
  update auth.users set email_confirmed_at = coalesce(email_confirmed_at, now()) where id = target;
end $function$
;
CREATE OR REPLACE FUNCTION public.admin_pay_agent(p_agent uuid, p_note text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_total numeric; v_n int; v_id uuid; a public.profiles; me public.profiles;
begin
  if not public.is_admin() then raise exception 'Réservé aux administrateurs'; end if;
  select * into a from public.profiles where id = p_agent;
  select * into me from public.profiles where id = auth.uid();
  select coalesce(sum((frais_aed - frais_envoi_aed) / 2), 0), count(*) into v_total, v_n
    from public.transactions where agent_id = p_agent and gain_paiement_id is null and statut <> 'ANNULEE';
  if v_n = 0 then raise exception 'Aucun gain à payer'; end if;
  insert into public.paiements_agents (agent_id, agent_nom, montant_aed, nb_transactions, paye_par, note)
  values (p_agent, a.nom, round(v_total, 2), v_n, me.nom, nullif(trim(p_note),''))
  returning id into v_id;
  update public.transactions set gain_paiement_id = v_id
   where agent_id = p_agent and gain_paiement_id is null and statut <> 'ANNULEE';
  return json_build_object('id', v_id, 'montant', round(v_total, 2), 'n', v_n);
end $function$
;
CREATE OR REPLACE FUNCTION public.admin_reset_operations(p_confirm text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public.is_super() then raise exception 'Réservé au super administrateur'; end if;
  if p_confirm is distinct from 'REINITIALISER' then raise exception 'Confirmation incorrecte'; end if;
  return public._reset_operations();
end $function$
;
CREATE OR REPLACE FUNCTION public.admin_set_password(target uuid, new_password text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'extensions'
AS $function$
begin
  if not public.is_super() then raise exception 'Réservé au super administrateur'; end if;
  if new_password is null or length(new_password) < 6 then
    raise exception 'Le mot de passe doit contenir au moins 6 caractères';
  end if;
  update auth.users
     set encrypted_password = extensions.crypt(new_password, extensions.gen_salt('bf')),
         email_confirmed_at = coalesce(email_confirmed_at, now()),
         updated_at = now()
   where id = target;
end $function$
;
CREATE OR REPLACE FUNCTION public.agent_create_versement(p_montant numeric, p_moyen text, p_note text, p_tx uuid[], p_methode text DEFAULT NULL::text, p_frais numeric DEFAULT 0)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_id uuid; me public.profiles; n int; share numeric;
begin
  select * into me from public.profiles where id = auth.uid() and statut = 'actif';
  if me.id is null or me.role not in ('AGENT','ADMIN') then raise exception 'Accès refusé'; end if;
  if p_montant is null or p_montant <= 0 then raise exception 'Montant invalide'; end if;
  if coalesce(p_frais,0) < 0 then raise exception 'Montant invalide'; end if;
  insert into public.versements (agent_id, agent_nom, montant_aed, moyen, note, methode_envoi, frais_envoi_aed)
  values (me.id, me.nom, p_montant, nullif(trim(coalesce(p_moyen, p_methode)),''), nullif(trim(p_note),''),
          nullif(trim(p_methode),''), coalesce(p_frais,0))
  returning id into v_id;
  update public.transactions set versement_id = v_id
   where id = any(coalesce(p_tx, '{}')) and agent_id = me.id and versement_id is null and statut <> 'ANNULEE';
  get diagnostics n = row_count;
  if n > 0 and coalesce(p_frais,0) > 0 then
    share := round(p_frais / n, 2);
    perform set_config('phavi.split_fee', 'on', true);
    update public.transactions
       set frais_envoi_aed = share, methode_envoi = coalesce(nullif(trim(p_methode),''), methode_envoi)
     where versement_id = v_id;
    update public.transactions
       set frais_envoi_aed = frais_envoi_aed + (p_frais - share * n)
     where id = (select id from public.transactions where versement_id = v_id order by created_at limit 1);
    perform set_config('phavi.split_fee', 'off', true);
  end if;
  return v_id;
end $function$
;
CREATE OR REPLACE FUNCTION public.auto_confirm_email()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  new.email_confirmed_at := coalesce(new.email_confirmed_at, now());
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.guard_comptes()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if auth.uid() is null then return new; end if;
  if not public.is_super() then raise exception 'Seul un super administrateur peut créer ou modifier un compte'; end if;
  if tg_op = 'INSERT' then
    new.valide := true; new.valide_par := public.my_nom(); new.valide_le := now(); new.solde_propose := null;
  end if;
  if new.proprietaire_id is null then raise exception 'Choisissez le validateur à qui appartient ce compte'; end if;
  new.propose_par := (select nom from profiles where id = new.proprietaire_id);
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.guard_mouvements()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare auto boolean := new.type = 'VERS_TOTAL' and new.transaction_id is not null
  and exists (select 1 from public.transactions t where t.id = new.transaction_id and t.statut = 'PAYEE');
  due numeric; deja numeric;
begin
  if auth.uid() is null then return new; end if;
  if new.type = 'VERS_TOTAL' and new.transaction_id is not null then
    select montant_bif + case when frais_paiement_qui = 'BENEF' then 0 else frais_paiement_bif end into due
      from public.transactions where id = new.transaction_id;
    select coalesce(sum(montant),0) into deja from public.mouvements where transaction_id = new.transaction_id and id <> new.id;
    if deja + new.montant > due then
      raise exception 'Trop placé : il reste % BIF à placer pour ce paiement', due - deja;
    end if;
  end if;
  if public.is_admin() then return new; end if;
  if auto then
    if tg_op = 'UPDATE' and old.statut = 'OK' and (new.montant is distinct from old.montant or new.compte_de is distinct from old.compte_de) then
      raise exception 'Ce placement est déjà enregistré : seul un admin peut le modifier';
    end if;
    new.statut := 'OK'; new.valide_par := 'Automatique (paiement)'; new.valide_le := now();
    return new;
  end if;
  if tg_op = 'INSERT' then
    new.statut := 'ATTENTE'; new.valide_par := null; new.valide_le := null;
  else
    if old.statut = 'OK' then raise exception 'Ce montant est déjà validé : seul un admin peut le modifier'; end if;
    new.statut := 'ATTENTE'; new.valide_par := null; new.valide_le := null;
  end if;
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.guard_profiles()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if auth.uid() is not null and new.super_admin is distinct from old.super_admin then
    raise exception 'Le statut de super administrateur ne peut pas être modifié depuis l''application';
  end if;
  if auth.uid() is not null and new.id = auth.uid() and old.super_admin
     and (new.role <> 'ADMIN' or new.statut <> 'actif') then
    raise exception 'Le super administrateur ne peut pas retirer son propre accès';
  end if;
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.guard_tx_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public.is_admin() then
    if new.montant_aed is distinct from old.montant_aed or new.frais_aed is distinct from old.frais_aed
       or new.taux_aed_usd is distinct from old.taux_aed_usd or new.taux_usd_bif is distinct from old.taux_usd_bif
       or new.montant_bif is distinct from old.montant_bif or new.agent_id is distinct from old.agent_id
       or new.client is distinct from old.client or new.beneficiaire is distinct from old.beneficiaire
       or new.beneficiaire_tel is distinct from old.beneficiaire_tel
       or new.gain_paiement_id is distinct from old.gain_paiement_id
       or ((new.frais_envoi_aed is distinct from old.frais_envoi_aed or new.methode_envoi is distinct from old.methode_envoi)
           and coalesce(current_setting('phavi.split_fee', true), '') <> 'on') then
      raise exception 'Seul un admin peut modifier les montants ou les noms';
    end if;
  end if;
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.guard_ventes()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare recu numeric; deja numeric;
begin
  select recu_montant into recu from public.versements where id = new.versement_id;
  if recu is null then raise exception 'Confirmez d''abord la réception de cet envoi'; end if;
  select coalesce(sum(quantite),0) into deja from public.ventes
   where versement_id = new.versement_id and id <> new.id;
  if deja + new.quantite > recu then
    raise exception 'Quantité trop élevée : il reste % à vendre sur cet envoi', recu - deja;
  end if;
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.guard_ventes_compte()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if auth.uid() is null or public.is_admin() then return new; end if;
  if tg_op = 'INSERT' then
    if new.compte_id is not null then new.compte_valide := false; new.compte_valide_par := null; new.compte_valide_le := null; end if;
  else
    if new.compte_valide and not old.compte_valide then raise exception 'Seul un admin peut valider ce montant'; end if;
    if new.compte_id is distinct from old.compte_id then new.compte_valide := new.compte_id is null; end if;
  end if;
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.guard_vs_montant_clients()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare att numeric;
begin
  if (old.statut = 'ENVOYE' and new.statut = 'RECU') or (old.kenya_kes is null and new.kenya_kes is not null) then
    att := public.vs_montant_attendu(new.id, new.frais_envoi_aed);
    if att is not null and abs(att - new.montant_aed) > 0.01 then
      raise exception 'Envoi non validable : le montant envoyé (% AED) n''est pas égal à l''argent des clients moins les frais d''envoi (% AED)', new.montant_aed, att;
    end if;
  end if;
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.guard_vs_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public.is_admin() then
    if new.montant_aed is distinct from old.montant_aed or new.agent_id is distinct from old.agent_id then
      raise exception 'Seul un admin peut modifier un montant';
    end if;
  end if;
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare first_admin boolean := not exists (select 1 from public.profiles where role = 'ADMIN');
begin
  insert into public.profiles (id, nom, email, role, pays, statut, can_edit)
  values (new.id,
          coalesce(nullif(trim(new.raw_user_meta_data->>'nom'),''), split_part(new.email,'@',1)),
          new.email,
          case when first_admin then 'ADMIN' else 'AGENT' end,
          case when first_admin then 'Burundi' else 'Dubaï' end,
          case when first_admin then 'actif' else 'en_attente' end,
          first_admin);
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.kenya_confirm(p_id uuid, p_aed numeric, p_kes numeric, p_taux numeric)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v public.versements; me public.profiles; bif numeric;
begin
  select * into me from public.profiles where id = auth.uid() and statut = 'actif';
  if me.id is null or me.role not in ('KENYA','ADMIN') then raise exception 'Accès refusé'; end if;
  select * into v from public.versements where id = p_id for update;
  if v.id is null then raise exception 'Envoi introuvable'; end if;
  if coalesce(v.methode_envoi, v.moyen, '') not ilike 'M-Pesa%' then raise exception 'Cet envoi ne passe pas par le Kenya'; end if;
  if v.statut = 'RECU' and v.kenya_kes is null then raise exception 'Cet envoi a déjà été confirmé à Bujumbura'; end if;
  if coalesce(p_aed,0) <= 0 or coalesce(p_kes,0) <= 0 or coalesce(p_taux,0) <= 0 then raise exception 'Montant invalide'; end if;
  bif := round(p_kes * p_taux, 0);
  update public.versements
     set statut = 'RECU', kenya_aed = p_aed, kenya_kes = p_kes, kenya_taux = p_taux, kenya_bif = bif,
         kenya_par = me.nom, kenya_le = now(),
         recu_montant = p_kes, recu_devise = 'KES', confirme_par = me.nom, confirme_le = now()
   where id = p_id;
  delete from public.ventes where versement_id = p_id;
  insert into public.ventes (versement_id, devise, quantite, taux, mode_reception, frais_bif, note, saisi_par, date)
  values (p_id, 'KES', p_kes, p_taux, 'Kenya', 0, 'KES achetés au Kenya', me.nom, current_date);
end $function$
;
CREATE OR REPLACE FUNCTION public.kenya_unconfirm(p_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public.is_admin() then raise exception 'Accès refusé'; end if;
  delete from public.ventes where versement_id = p_id;
  update public.versements
     set statut = 'ENVOYE', kenya_aed = null, kenya_kes = null, kenya_taux = null, kenya_bif = null,
         kenya_par = null, kenya_le = null, kenya_bif_recu = null,
         recu_montant = null, recu_devise = null, confirme_par = null, confirme_le = null
   where id = p_id and kenya_kes is not null;
end $function$
;
CREATE OR REPLACE FUNCTION public.mark_journal_seen()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  update public.profiles set journal_vu_le = now() where id = auth.uid();
end $function$
;
CREATE OR REPLACE FUNCTION public.resplit_versement_fee(p_vs uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare fee numeric; n int; share numeric; first_id uuid;
begin
  if p_vs is null then return; end if;
  select frais_envoi_aed into fee from public.versements where id = p_vs;
  if fee is null then return; end if;
  select count(*) into n from public.transactions where versement_id = p_vs and statut <> 'ANNULEE';
  perform set_config('phavi.split_fee', 'on', true);
  update public.transactions set frais_envoi_aed = 0
   where versement_id = p_vs and statut = 'ANNULEE' and frais_envoi_aed <> 0;
  if n > 0 then
    share := round(fee / n, 2);
    update public.transactions set frais_envoi_aed = share
     where versement_id = p_vs and statut <> 'ANNULEE' and frais_envoi_aed is distinct from share;
    select id into first_id from public.transactions where versement_id = p_vs and statut <> 'ANNULEE' order by created_at, id limit 1;
    update public.transactions set frais_envoi_aed = share + (fee - share * n) where id = first_id and fee - share * n <> 0;
  end if;
  perform set_config('phavi.split_fee', 'off', true);
end $function$
;
CREATE OR REPLACE FUNCTION public.tx_clear_fee_when_unlinked()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if old.versement_id is not null and new.versement_id is null then
    new.frais_envoi_aed := 0;
    new.methode_envoi := null;
  end if;
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.tx_fee_resplit()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if tg_op = 'DELETE' then
    perform public.resplit_versement_fee(old.versement_id);
    return old;
  end if;
  if (new.statut = 'ANNULEE') is distinct from (old.statut = 'ANNULEE') or new.versement_id is distinct from old.versement_id then
    perform public.resplit_versement_fee(new.versement_id);
    if old.versement_id is distinct from new.versement_id then perform public.resplit_versement_fee(old.versement_id); end if;
  end if;
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.tx_paid_by_caleb(p_tx uuid, p_note text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare t public.transactions; me public.profiles; kname text;
begin
  select * into me from public.profiles where id = auth.uid() and statut = 'actif';
  if me.id is null or me.role not in ('BUJA','ADMIN') then raise exception 'Accès refusé'; end if;
  select * into t from public.transactions where id = p_tx for update;
  if t.id is null then raise exception 'Transaction introuvable'; end if;
  if t.statut <> 'EN_ATTENTE' then raise exception 'Cette transaction n''est plus à payer'; end if;
  select nom into kname from public.profiles where role = 'KENYA' and statut = 'actif' order by created_at limit 1;
  update public.transactions set statut = 'PAYEE', valide_par = coalesce(kname, 'Kenya') || ' (Kenya)', valide_le = now() where id = p_tx;
  insert into public.caleb_mouvements (type, montant, beneficiaire, beneficiaire_tel, transaction_id, note, saisi_par, confirme_par, confirme_le)
  values ('BENEF', t.montant_bif, t.beneficiaire, t.beneficiaire_tel, t.id, nullif(trim(p_note),''), me.nom, me.nom, now());
end $function$
;
CREATE OR REPLACE FUNCTION public.tx_paye_par()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.statut = 'PAYEE' and (old.statut is distinct from 'PAYEE') and auth.uid() is not null then new.paye_par_id := auth.uid(); end if;
  if new.statut <> 'PAYEE' then new.paye_par_id := null; end if;
  if auth.uid() is not null and not public.is_admin() and new.paye_depuis is not null
     and new.paye_depuis is distinct from old.paye_depuis and not public.owns_compte(new.paye_depuis) then
    raise exception 'Vous ne pouvez payer que depuis vos propres comptes';
  end if;
  return new;
end $function$
;
CREATE OR REPLACE FUNCTION public.undo_payment_effects()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if old.statut = 'PAYEE' and (new.statut <> 'PAYEE' or new.paye_depuis is distinct from old.paye_depuis) then
    delete from public.mouvements where transaction_id = new.id;
  end if;
  return new;
end $function$
;

-- ===== triggers =====
CREATE TRIGGER guard_comptes BEFORE INSERT OR UPDATE ON public.comptes FOR EACH ROW EXECUTE FUNCTION guard_comptes();
CREATE TRIGGER guard_mouvements BEFORE INSERT OR UPDATE ON public.mouvements FOR EACH ROW EXECUTE FUNCTION guard_mouvements();
CREATE TRIGGER guard_profiles BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION guard_profiles();
CREATE TRIGGER guard_tx_update BEFORE UPDATE ON public.transactions FOR EACH ROW EXECUTE FUNCTION guard_tx_update();
CREATE TRIGGER tx_fee_resplit AFTER DELETE OR UPDATE ON public.transactions FOR EACH ROW EXECUTE FUNCTION tx_fee_resplit();
CREATE TRIGGER undo_payment_effects AFTER UPDATE ON public.transactions FOR EACH ROW EXECUTE FUNCTION undo_payment_effects();
CREATE TRIGGER z_tx_clear_fee_when_unlinked BEFORE UPDATE ON public.transactions FOR EACH ROW EXECUTE FUNCTION tx_clear_fee_when_unlinked();
CREATE TRIGGER z_tx_paye_par BEFORE UPDATE ON public.transactions FOR EACH ROW EXECUTE FUNCTION tx_paye_par();
CREATE TRIGGER auto_confirm_email BEFORE INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.auto_confirm_email();
CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
CREATE TRIGGER guard_ventes BEFORE INSERT OR UPDATE ON public.ventes FOR EACH ROW EXECUTE FUNCTION guard_ventes();
CREATE TRIGGER guard_ventes_compte BEFORE INSERT OR UPDATE ON public.ventes FOR EACH ROW EXECUTE FUNCTION guard_ventes_compte();
CREATE TRIGGER guard_vs_update BEFORE UPDATE ON public.versements FOR EACH ROW EXECUTE FUNCTION guard_vs_update();
CREATE TRIGGER z_guard_vs_montant_clients BEFORE UPDATE ON public.versements FOR EACH ROW EXECUTE FUNCTION guard_vs_montant_clients();

-- ===== policies =====
create policy cm_delete on public.caleb_mouvements as PERMISSIVE for DELETE to authenticated using ((is_admin() OR (is_staff() AND (type <> 'AJUST'::text)) OR (is_kenya() AND (confirme_par IS NULL) AND (type = ANY (ARRAY['NAOMIE'::text, 'BENEF'::text])) AND (statut = 'ATTENTE'::text))));
create policy cm_insert on public.caleb_mouvements as PERMISSIVE for INSERT to authenticated with check ((is_admin() OR (is_staff() AND (type = ANY (ARRAY['NAOMIE'::text, 'BENEF'::text]))) OR (is_kenya() AND (type = ANY (ARRAY['NAOMIE'::text, 'BENEF'::text])) AND (montant > (0)::numeric) AND (statut = 'ATTENTE'::text) AND (montant_recu IS NULL) AND (confirme_par IS NULL) AND (transaction_id IS NULL))));
create policy cm_select on public.caleb_mouvements as PERMISSIVE for SELECT to authenticated using ((is_staff() OR is_kenya()));
create policy cm_update on public.caleb_mouvements as PERMISSIVE for UPDATE to authenticated using (is_staff()) with check (is_staff());
create policy comptes_delete on public.comptes as PERMISSIVE for DELETE to public using (is_super());
create policy comptes_insert on public.comptes as PERMISSIVE for INSERT to public with check (is_super());
create policy comptes_select on public.comptes as PERMISSIVE for SELECT to public using ((is_admin() OR (proprietaire_id = auth.uid())));
create policy comptes_update on public.comptes as PERMISSIVE for UPDATE to public using (is_super()) with check (is_super());
create policy jv_insert on public.journal_validations as PERMISSIVE for INSERT to authenticated with check ((is_admin() AND (decide_par_id = auth.uid())));
create policy jv_select on public.journal_validations as PERMISSIVE for SELECT to public using ((is_admin() OR (is_staff() AND (saisi_par = my_nom()))));
create policy mouvements_delete on public.mouvements as PERMISSIVE for DELETE to public using ((is_admin() OR (is_staff() AND (statut = 'ATTENTE'::text) AND (owns_compte(compte_de) OR owns_compte(compte_vers)))));
create policy mouvements_insert on public.mouvements as PERMISSIVE for INSERT to public with check ((is_admin() OR (is_staff() AND ((compte_de IS NULL) OR owns_compte(compte_de)) AND ((compte_vers IS NULL) OR owns_compte(compte_vers)))));
create policy mouvements_select on public.mouvements as PERMISSIVE for SELECT to public using ((is_admin() OR owns_compte(compte_de) OR owns_compte(compte_vers)));
create policy mouvements_update on public.mouvements as PERMISSIVE for UPDATE to public using ((is_admin() OR (is_staff() AND (statut = 'ATTENTE'::text) AND (owns_compte(compte_de) OR owns_compte(compte_vers))))) with check ((is_admin() OR (is_staff() AND ((compte_de IS NULL) OR owns_compte(compte_de)) AND ((compte_vers IS NULL) OR owns_compte(compte_vers)))));
create policy pa_delete on public.paiements_agents as PERMISSIVE for DELETE to authenticated using (is_admin());
create policy pa_select on public.paiements_agents as PERMISSIVE for SELECT to authenticated using ((is_admin() OR (is_active_agent() AND (agent_id = auth.uid()))));
create policy profiles_delete_super on public.profiles as PERMISSIVE for DELETE to authenticated using ((is_super() AND (id <> auth.uid())));
create policy profiles_select on public.profiles as PERMISSIVE for SELECT to authenticated using (((id = auth.uid()) OR is_staff()));
create policy profiles_update_super on public.profiles as PERMISSIVE for UPDATE to authenticated using (is_super()) with check (is_super());
create policy tx_delete on public.transactions as PERMISSIVE for DELETE to authenticated using ((is_admin() OR (is_active_agent() AND (agent_id = auth.uid()) AND (statut = 'EN_ATTENTE'::text))));
create policy tx_insert on public.transactions as PERMISSIVE for INSERT to authenticated with check (((is_active_agent() OR is_admin()) AND (agent_id = auth.uid()) AND (statut = 'EN_ATTENTE'::text)));
create policy tx_select on public.transactions as PERMISSIVE for SELECT to authenticated using ((is_staff() OR (is_active_agent() AND (agent_id = auth.uid()))));
create policy tx_update_staff on public.transactions as PERMISSIVE for UPDATE to authenticated using (is_staff()) with check (is_staff());
create policy ventes_delete on public.ventes as PERMISSIVE for DELETE to public using ((is_admin() OR (is_staff() AND ((compte_id IS NULL) OR owns_compte(compte_id)))));
create policy ventes_insert on public.ventes as PERMISSIVE for INSERT to public with check ((is_admin() OR (is_staff() AND owns_compte(compte_id))));
create policy ventes_select on public.ventes as PERMISSIVE for SELECT to public using ((is_admin() OR (is_staff() AND ((compte_id IS NULL) OR owns_compte(compte_id)))));
create policy ventes_update on public.ventes as PERMISSIVE for UPDATE to public using ((is_admin() OR (is_staff() AND owns_compte(compte_id)))) with check ((is_admin() OR (is_staff() AND owns_compte(compte_id))));
create policy vs_delete on public.versements as PERMISSIVE for DELETE to authenticated using ((is_admin() OR (is_active_agent() AND (agent_id = auth.uid()) AND (statut = 'ENVOYE'::text))));
create policy vs_insert on public.versements as PERMISSIVE for INSERT to authenticated with check (((is_active_agent() AND (agent_id = auth.uid()) AND (statut = 'ENVOYE'::text)) OR is_admin()));
create policy vs_select on public.versements as PERMISSIVE for SELECT to authenticated using ((is_staff() OR (is_active_agent() AND (agent_id = auth.uid())) OR (is_kenya() AND (COALESCE(methode_envoi, moyen, ''::text) ~~* 'M-Pesa%'::text))));
create policy vs_update_staff on public.versements as PERMISSIVE for UPDATE to authenticated using (is_staff()) with check (is_staff());

-- ===== grants (same as the old database) =====
revoke all on public.caleb_mouvements, public.comptes, public.journal_validations, public.mouvements, public.paiements_agents,
  public.profiles, public.transactions, public.ventes, public.versements from anon;
revoke execute on function public.agent_create_versement(numeric, text, text, uuid[], text, numeric), public.admin_set_password(uuid, text),
  public.admin_confirm_user(uuid), public.admin_pay_agent(uuid, text), public.kenya_confirm(uuid, numeric, numeric, numeric),
  public.kenya_unconfirm(uuid), public.tx_paid_by_caleb(uuid, text), public.admin_reset_operations(text), public.mark_journal_seen() from anon, public;
grant execute on function public.agent_create_versement(numeric, text, text, uuid[], text, numeric), public.admin_set_password(uuid, text),
  public.admin_confirm_user(uuid), public.admin_pay_agent(uuid, text), public.kenya_confirm(uuid, numeric, numeric, numeric),
  public.kenya_unconfirm(uuid), public.tx_paid_by_caleb(uuid, text), public.admin_reset_operations(text), public.mark_journal_seen() to authenticated;
revoke execute on function public.guard_comptes(), public.handle_new_user(), public._reset_operations(), public.auto_confirm_email(),
  public.guard_profiles(), public.guard_ventes_compte(), public.undo_payment_effects(), public.guard_mouvements(),
  public.resplit_versement_fee(uuid), public.tx_fee_resplit(), public.tx_clear_fee_when_unlinked() from anon, authenticated, public;
