-- PostgreSQL de referência. Aplicar por migração no serviço oficial.
-- Não inserir versões fictícias na inicialização. Sem linha, retornar 503.
BEGIN;

CREATE TABLE app_version_current (
    platform       varchar(7)  NOT NULL CHECK (platform IN ('ANDROID','IOS','WEB')),
    channel        varchar(10) NOT NULL CHECK (channel IN ('PRODUCTION','TEST')),
    version_name   text NOT NULL CHECK (length(btrim(version_name)) > 0 AND version_name = btrim(version_name)),
    build_number   bigint NOT NULL CHECK (build_number > 0),
    revision       bigint NOT NULL DEFAULT 1 CHECK (revision > 0),
    update_url     text NOT NULL CHECK (update_url LIKE 'https://%'),
    message        text NOT NULL CHECK (length(btrim(message)) > 0),
    changed_at     timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by     text NOT NULL CHECK (length(btrim(changed_by)) > 0),
    PRIMARY KEY (platform, channel)
);

CREATE TABLE app_version_history (
    platform       varchar(7) NOT NULL,
    channel        varchar(10) NOT NULL,
    revision       bigint NOT NULL,
    version_name   text NOT NULL,
    build_number   bigint NOT NULL,
    update_url     text NOT NULL,
    message        text NOT NULL,
    changed_at     timestamptz NOT NULL,
    changed_by     text NOT NULL,
    PRIMARY KEY (platform, channel, revision)
);

CREATE FUNCTION ezdoc_record_version() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF (NEW.platform, NEW.channel) IS DISTINCT FROM (OLD.platform, OLD.channel) THEN
            RAISE EXCEPTION 'A chave da publicação não pode ser alterada';
        END IF;
        NEW.revision := OLD.revision + 1;
    ELSE
        NEW.revision := 1;
    END IF;
    NEW.changed_at := clock_timestamp();
    RETURN NEW;
END;
$$;

CREATE TRIGGER ezdoc_before_release
BEFORE INSERT OR UPDATE ON app_version_current
FOR EACH ROW EXECUTE FUNCTION ezdoc_record_version();

CREATE FUNCTION ezdoc_audit_version() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO app_version_history
        (platform, channel, revision, version_name, build_number, update_url, message, changed_at, changed_by)
    VALUES
        (NEW.platform, NEW.channel, NEW.revision, NEW.version_name, NEW.build_number,
         NEW.update_url, NEW.message, NEW.changed_at, NEW.changed_by);
    RETURN NEW;
END;
$$;

CREATE TRIGGER ezdoc_after_release
AFTER INSERT OR UPDATE ON app_version_current
FOR EACH ROW EXECUTE FUNCTION ezdoc_audit_version();

COMMIT;

-- Leitura parametrizada de V01. O ambiente determina quais canais são aceitos.
-- SELECT platform, channel, version_name AS "version", build_number AS "build",
--        revision, update_url AS "updateUrl", message, clock_timestamp() AS "serverTime"
-- FROM app_version_current WHERE platform = $1 AND channel = $2;

-- Publicação pelo serviço interno, após autorização e verificação da loja/CDN.
-- A revisão esperada evita sobrescrever uma publicação concorrente.
-- UPDATE app_version_current
-- SET version_name = $3, build_number = $4, update_url = $5, message = $6, changed_by = $7
-- WHERE platform = $1 AND channel = $2 AND revision = $8 RETURNING revision;
-- Exigir exatamente uma linha afetada. Para publicação inicial usar INSERT simples.
-- No rollback, publicar novamente os valores ainda instaláveis com nova revisão.
-- Dar ao usuário de leitura apenas SELECT na tabela corrente.
-- A identidade do publicador vem do servidor. Não expor escrita ao aplicativo.
