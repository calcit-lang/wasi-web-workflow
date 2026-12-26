
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |wasi.app
  :entries $ {}
    :default $ {} (:description "|Pure domain & protocol self-check entry") (:init-fn 'wasi.app.main/main!) (:reload-fn 'wasi.app.main/reload!) (:target :native)
      :feature-policy $ {} $ :dynamic :error
      :modules $ []
    :http $ {}
      :description "|WASI HTTP 0.2 incoming-handler entry for Spin and wasmtime serve"
      :init-fn 'wasi.app.http/handle-request
      :mode :native
      :reload-fn 'wasi.app.http/reload!
      :feature-policy $ {} $ :dynamic :error
      :modules $ []
  :files $ {}
    'wasi.app.config $ %{} 'FileEntry
      :defs $ {}
        'AppConfig $ %{} 'CodeEntry
          :code $ quote $ defstruct AppConfig (:unionid-token String) (:jwt-secret Buffer) (:cookie-key Buffer) (:cookie-name String) (:cron-secret String)
            :bootstrap-admin-secret $ Option String
            :dev-mode Bool
          :schema $ quote StructDef
        'build-app-config $ %{} 'CodeEntry
          :code $ quote $ defn build-app-config (app-env unionid-tok jwt-sec cookie-hex cron-sec bootstrap-sec)
            fn-type $ Fn (Option String) (Option String) (Option String) (Option String) (Option String) (Option String)
              -> $ Result AppConfig String
            let
                dev? $ dev-env? app-env
              match (resolve-secret unionid-tok dev? |wasi-workflow-dev-unionid-token-2026 |UNIONID_AUTH_TOKEN)
                (:err msg) (Result :err msg)
                (:ok resolved-unid)
                  match (resolve-secret jwt-sec dev? |wasi-workflow-dev-jwt-hs256-secret-key-2026! |APP_JWT_SECRET)
                    (:err msg) (Result :err msg)
                    (:ok resolved-jwt-str)
                      let
                          jwt-buf $ .to-utf8-bytes resolved-jwt-str
                        if
                          < (.len jwt-buf) 32
                          Result :err "|APP_JWT_SECRET must be at least 32 UTF-8 bytes for HS256"
                          match
                            resolve-secret cookie-hex dev? |0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef |APP_COOKIE_KEY_HEX
                            (:err msg) (Result :err msg)
                            (:ok resolved-cookie-hex)
                              if
                                not= (.len resolved-cookie-hex) 64
                                Result :err "|APP_COOKIE_KEY_HEX must be exactly 64 hexadecimal characters (32 bytes)"
                                match (hex->buffer resolved-cookie-hex)
                                  (:err msg)
                                    Result :err $ str "|invalid APP_COOKIE_KEY_HEX: " msg
                                  (:ok cookie-buf)
                                    if
                                      not= (.len cookie-buf) 32
                                      Result :err "|APP_COOKIE_KEY_HEX decoded length must be 32 bytes"
                                      match (resolve-secret cron-sec dev? |wasi-workflow-dev-cron-secret-2026 |APP_CRON_SECRET)
                                        (:err msg) (Result :err msg)
                                        (:ok resolved-cron)
                                          if
                                            < (.len resolved-cron) 16
                                            Result :err "|APP_CRON_SECRET must be at least 16 characters"
                                            let
                                                resolved-bootstrap $ match (non-empty-opt bootstrap-sec)
                                                  (:some val) (Some val)
                                                  (:none)
                                                    if dev? (Some |wasi-workflow-dev-bootstrap-admin-2026) None
                                              Result :ok $ AppConfig :unionid-token resolved-unid :jwt-secret jwt-buf :cookie-key cookie-buf :cookie-name |sid :cron-secret resolved-cron :bootstrap-admin-secret resolved-bootstrap :dev-mode dev?
          :schema $ quote $ Fn (Option String) (Option String) (Option String) (Option String) (Option String) (Option String)
            -> $ Result AppConfig String
          :tests $ [] $ %{} 'TestEntry (:name |fail-closed-prod-and-dev-opt-in)
            :code $ quote $ do
              assert= true $ .err? $ wasi.app.config/build-app-config None None None None None None
              assert= true $ .err? $ wasi.app.config/build-app-config (Some |production) (Some |tok) (Some |too-short)
                Some |0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
                Some |cron-secret-long-enough
                , None
              assert= true $ .err? $ wasi.app.config/build-app-config (Some |dev) None None (Some |badhex) None None
              match
                wasi.app.config/build-app-config (Some |dev) None None None None None
                (:err msg) (raise msg)
                (:ok cfg)
                  do
                    assert= true $ :dev-mode cfg
                    assert= |sid $ :cookie-name cfg
                    assert= 32 $ .len $ :cookie-key cfg
                    assert= true $ >=
                      .len $ :jwt-secret cfg
                      , 32
            :tags $ #{} :pure
        'dev-env? $ %{} 'CodeEntry
          :code $ quote $ defn dev-env? (env-opt)
            fn-type $ Fn (Option String) (-> Bool)
            match env-opt
              (:none) false
              (:some raw)
                let
                    trimmed $ .trim raw "| "
                  or (= trimmed |dev)
                    or (= trimmed |development) (= trimmed |local)
          :schema $ quote $ Fn (Option String) (-> Bool)
        'load-app-config $ %{} 'CodeEntry
          :code $ quote $ defn load-app-config ()
            fn-type $ Fn
              -> $ Result AppConfig String
              :features :env :io
            build-app-config (get-env |APP_ENV) (get-env |UNIONID_AUTH_TOKEN) (get-env |APP_JWT_SECRET) (get-env |APP_COOKIE_KEY_HEX) (get-env |APP_CRON_SECRET) (get-env |APP_BOOTSTRAP_ADMIN_SECRET)
          :schema $ quote $ Fn
            -> $ Result AppConfig String
            :features :env :io
        'non-empty-opt $ %{} 'CodeEntry
          :code $ quote $ defn non-empty-opt (opt)
            fn-type $ Fn (Option String)
              -> $ Option String
            match opt
              (:none) None
              (:some raw)
                let
                    trimmed $ .trim raw "| "
                  if (.empty? trimmed) None $ Some trimmed
          :schema $ quote $ Fn (Option String)
            -> $ Option String
        'resolve-secret $ %{} 'CodeEntry
          :code $ quote $ defn resolve-secret (opt dev? dev-fallback env-name)
            fn-type $ Fn (Option String) Bool String String $ -> (Result String String)
            match (non-empty-opt opt)
              (:some val) (Result :ok val)
              (:none)
                if dev? (Result :ok dev-fallback)
                  Result :err $ str "|missing required secret environment variable " env-name "| (set APP_ENV=dev to allow local development defaults)"
          :schema $ quote $ Fn (Option String) Bool String String
            -> $ Result String String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.config $ :require
          calcit.web.auth :refer $ hex->buffer
    'wasi.app.db $ %{} 'FileEntry
      :defs $ {}
        'accumulate-state-counts-loop $ %{} 'CodeEntry
          :code $ quote $ defn accumulate-state-counts-loop (rows idx total acc)
            fn-type $ Fn
              List $ Map String UnidValue
              , Number Number (Map String Number)
                -> $ Result (Map String Number) UnidError
            if (>= idx total) (Result :ok acc)
              match (.get rows idx)
                (:none) (Result :ok acc)
                (:some row)
                  match (row-text row |state_tag)
                    (:err msg)
                      Result :err $ decode-err msg
                    (:ok tag)
                      match (row-safe-int row |total)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok cnt)
                          recur rows (+ idx 1) total $ .assoc acc tag cnt
          :schema $ quote $ Fn
            List $ Map String UnidValue
            , Number Number (Map String Number)
              -> $ Result (Map String Number) UnidError
        'db-admin-summary $ %{} 'CodeEntry
          :code $ quote $ defn db-admin-summary (client req-id)
            fn-type $ Fn UnidClientConfig String $ -> (Result AdminSummary UnidError)
            match (db-count-users client req-id)
              (:err err) (Result :err err)
              (:ok users-cnt)
                let
                    task-sql "|from tasks\nderive state_tag = match state {\n  Pending => \"pending\"\n  Running {..} => \"running\"\n  Done {..} => \"done\"\n  Expired {..} => \"expired\"\n}\ngroup state_tag {\n  aggregate {total = count}\n}\nsort state_tag"
                    task-q $ query-request (str req-id |-task-agg) task-sql
                  match (execute client task-q)
                    (:err err) (Result :err err)
                    (:ok task-resp)
                      let
                          trows $ :rows task-resp
                          init-counts $ {} (|pending 0) (|running 0) (|done 0) (|expired 0)
                        match
                          accumulate-state-counts-loop trows 0 (.len trows) init-counts
                          (:err err) (Result :err err)
                          (:ok counts)
                            let
                                cron-q $ query-request (str req-id |-cron-agg) "|from cron_runs\naggregate {\n  runs = count\n  swept = sum swept_count\n}"
                              match (execute client cron-q)
                                (:err err) (Result :err err)
                                (:ok cron-resp)
                                  match
                                    .first $ :rows cron-resp
                                    (:none)
                                      Result :ok $ AdminSummary :users-total users-cnt :tasks-pending
                                        .unwrap-or (.get counts |pending) 0
                                        , :tasks-running
                                          .unwrap-or (.get counts |running) 0
                                          , :tasks-done
                                            .unwrap-or (.get counts |done) 0
                                            , :tasks-expired
                                              .unwrap-or (.get counts |expired) 0
                                              , :cron-runs-total 0 :cron-swept-total 0
                                    (:some crow)
                                      match (row-safe-int crow |runs)
                                        (:err msg)
                                          Result :err $ decode-err msg
                                        (:ok cron-runs)
                                          match (row-safe-int crow |swept)
                                            (:err msg)
                                              Result :err $ decode-err msg
                                            (:ok cron-swept)
                                              Result :ok $ AdminSummary :users-total users-cnt :tasks-pending
                                                .unwrap-or (.get counts |pending) 0
                                                , :tasks-running
                                                  .unwrap-or (.get counts |running) 0
                                                  , :tasks-done
                                                    .unwrap-or (.get counts |done) 0
                                                    , :tasks-expired
                                                      .unwrap-or (.get counts |expired) 0
                                                      , :cron-runs-total cron-runs :cron-swept-total cron-swept
          :schema $ quote $ Fn UnidClientConfig String
            -> $ Result AdminSummary UnidError
        'db-complete-task $ %{} 'CodeEntry
          :code $ quote $ defn db-complete-task (client req-id task-id owner-email now-ms)
            fn-type $ Fn UnidClientConfig String Number String Number $ ->
              Result (Option TaskRecord) UnidError
            let
                sql "|update tasks\nfilter id == $id && owner_email == $owner\nfilter match state {\n  Running {..} => true\n  _ => false\n}\nset state = match state {\n  Running {..} => Done {completed_at_ms: $now_ms}\n  current => current\n}\nreturning"
                q0 $ query-request (str req-id |-complete-task) sql
                q1 $ with-param q0 |id $ unid-int task-id
                q2 $ with-param q1 |owner $ unid-text owner-email
                q $ with-param q2 |now_ms $ unid-int now-ms
              match (execute client q)
                (:err err) (Result :err err)
                (:ok resp)
                  match
                    .first $ :rows resp
                    (:none) (Result :ok None)
                    (:some row)
                      match (decode-task-row row)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok task)
                          Result :ok $ Some task
          :schema $ quote $ Fn UnidClientConfig String Number String Number
            -> $ Result (Option TaskRecord) UnidError
        'db-count-users $ %{} 'CodeEntry
          :code $ quote $ defn db-count-users (client req-id)
            fn-type $ Fn UnidClientConfig String $ -> (Result Number UnidError)
            let
                q $ query-request (str req-id |-users-count) "|from users\naggregate {total = count}"
              match (execute client q)
                (:err err) (Result :err err)
                (:ok resp)
                  match
                    .first $ :rows resp
                    (:none) (Result :ok 0)
                    (:some row)
                      match (row-safe-int row |total)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok cnt) (Result :ok cnt)
          :schema $ quote $ Fn UnidClientConfig String
            -> $ Result Number UnidError
        'db-create-task $ %{} 'CodeEntry
          :code $ quote $ defn db-create-task (client req-id owner-email title due-opt idem-opt now-ms)
            fn-type $ Fn UnidClientConfig String String String (Option Number) (Option String) Number $ -> (Result TaskCreateResult UnidError)
            match idem-opt
              (:none)
                match (db-next-task-id client req-id)
                  (:err err) (Result :err err)
                  (:ok next-id)
                    let
                        row-val $ encode-new-task-row next-id owner-email title due-opt now-ms
                        q $ with-param
                          query-request (str req-id |-ins-task) "|insert tasks $row\nreturning"
                          , |row row-val
                      match (execute client q)
                        (:err err) (Result :err err)
                        (:ok resp)
                          match
                            .first $ :rows resp
                            (:none)
                              Result :err $ decode-err "|insert tasks returned no rows"
                            (:some row)
                              match (decode-task-row row)
                                (:err msg)
                                  Result :err $ decode-err msg
                                (:ok task)
                                  Result :ok $ TaskCreateResult :task task :replayed false
              (:some raw-idem)
                let
                    slot-key $ str |task: $ sha256 (str owner-email |: raw-idem)
                  match (db-resolve-task-slot client req-id slot-key now-ms)
                    (:err err) (Result :err err)
                    (:ok slot)
                      let
                          row-val $ encode-new-task-row (:entity-id slot) owner-email title due-opt $ :created-at-ms slot
                          base-q $ with-param
                            query-request (str req-id |-ins-task-idem) "|insert tasks $row\nreturning"
                            , |row row-val
                          q $ with-idempotency-key base-q slot-key
                        match (execute client q)
                          (:err err) (Result :err err)
                          (:ok resp)
                            match
                              .first $ :rows resp
                              (:none)
                                Result :err $ decode-err "|idempotent insert tasks returned no rows"
                              (:some row)
                                match (decode-task-row row)
                                  (:err msg)
                                    Result :err $ decode-err msg
                                  (:ok task)
                                    Result :ok $ TaskCreateResult :task task :replayed $ extract-replayed resp
          :schema $ quote $ Fn UnidClientConfig String String String (Option Number) (Option String) Number
            -> $ Result TaskCreateResult UnidError
        'db-find-owner-task $ %{} 'CodeEntry
          :code $ quote $ defn db-find-owner-task (client req-id task-id owner-email)
            fn-type $ Fn UnidClientConfig String Number String $ ->
              Result (Option TaskRecord) UnidError
            let
                q0 $ query-request (str req-id |-find-task) "|from tasks\nfilter id == $id && owner_email == $owner\ntake 1"
                q1 $ with-param q0 |id $ unid-int task-id
                q $ with-param q1 |owner $ unid-text owner-email
              match (execute client q)
                (:err err) (Result :err err)
                (:ok resp)
                  match
                    .first $ :rows resp
                    (:none) (Result :ok None)
                    (:some row)
                      match (decode-task-row row)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok task)
                          Result :ok $ Some task
          :schema $ quote $ Fn UnidClientConfig String Number String
            -> $ Result (Option TaskRecord) UnidError
        'db-find-user-by-email $ %{} 'CodeEntry
          :code $ quote $ defn db-find-user-by-email (client req-id email)
            fn-type $ Fn UnidClientConfig String String $ ->
              Result (Option UserRecord) UnidError
            let
                q $ with-param
                  query-request (str req-id |-find-user) "|from users\nfilter email == $email\ntake 1"
                  , |email $ unid-text email
              match (execute client q)
                (:err err) (Result :err err)
                (:ok resp)
                  match
                    .first $ :rows resp
                    (:none) (Result :ok None)
                    (:some row)
                      match (decode-user-row row)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok user)
                          Result :ok $ Some user
          :schema $ quote $ Fn UnidClientConfig String String
            -> $ Result (Option UserRecord) UnidError
        'db-health $ %{} 'CodeEntry
          :code $ quote $ defn db-health (client)
            fn-type $ Fn UnidClientConfig $ -> (Result HealthStatus UnidError)
            health client
          :schema $ quote $ Fn UnidClientConfig
            -> $ Result HealthStatus UnidError
        'db-insert-user $ %{} 'CodeEntry
          :code $ quote $ defn db-insert-user (client req-id user)
            fn-type $ Fn UnidClientConfig String UserRecord $ -> (Result UserRecord UnidError)
            let
                q $ with-param
                  query-request (str req-id |-ins-user) "|insert users $row\nreturning"
                  , |row $ encode-user-row user
              match (execute client q)
                (:err err) (Result :err err)
                (:ok resp)
                  match
                    .first $ :rows resp
                    (:none)
                      Result :err $ decode-err "|insert users returned no rows"
                    (:some row)
                      match (decode-user-row row)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok saved) (Result :ok saved)
          :schema $ quote $ Fn UnidClientConfig String UserRecord
            -> $ Result UserRecord UnidError
        'db-list-tasks-page $ %{} 'CodeEntry
          :code $ quote $ defn db-list-tasks-page (client req-id owner-email page-spec)
            fn-type $ Fn UnidClientConfig String String PageSpec $ -> (Result TaskPageResult UnidError)
            let
                base-q $ with-param
                  query-request (str req-id |-list-tasks) "|from tasks\nfilter owner_email == $owner\nsort id"
                  , |owner $ unid-text owner-email
                q $ with-page base-q page-spec
              match (execute client q)
                (:err err) (Result :err err)
                (:ok resp)
                  match (:page resp)
                    (:none)
                      Result :err $ decode-err "|missing pagination metadata in unionid response"
                    (:some pg)
                      let
                          rows $ :rows resp
                          empty-tasks $ assert-type ([]) (List TaskRecord)
                        match
                          decode-task-rows-loop rows 0 (.len rows) empty-tasks
                          (:err err) (Result :err err)
                          (:ok items)
                            Result :ok $ TaskPageResult :items items :page pg
          :schema $ quote $ Fn UnidClientConfig String String PageSpec
            -> $ Result TaskPageResult UnidError
        'db-next-id-from-query $ %{} 'CodeEntry
          :code $ quote $ defn db-next-id-from-query (client req-id query-src)
            fn-type $ Fn UnidClientConfig String String $ -> (Result Number UnidError)
            let
                q $ query-request req-id query-src
              match (execute client q)
                (:err err) (Result :err err)
                (:ok resp)
                  match
                    .first $ :rows resp
                    (:none) (Result :ok 1)
                    (:some row)
                      match (decode-opt-int-col row |max_id)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok max-opt)
                          match max-opt
                            (:none) (Result :ok 1)
                            (:some max-val)
                              Result :ok $ + max-val 1
          :schema $ quote $ Fn UnidClientConfig String String
            -> $ Result Number UnidError
        'db-next-task-id $ %{} 'CodeEntry
          :code $ quote $ defn db-next-task-id (client req-id)
            fn-type $ Fn UnidClientConfig String $ -> (Result Number UnidError)
            db-next-id-from-query client (str req-id |-next-tid) "|from tasks\naggregate {max_id = max id}"
          :schema $ quote $ Fn UnidClientConfig String
            -> $ Result Number UnidError
        'db-next-user-id $ %{} 'CodeEntry
          :code $ quote $ defn db-next-user-id (client req-id)
            fn-type $ Fn UnidClientConfig String $ -> (Result Number UnidError)
            db-next-id-from-query client (str req-id |-next-uid) "|from users\naggregate {max_id = max id}"
          :schema $ quote $ Fn UnidClientConfig String
            -> $ Result Number UnidError
        'db-resolve-task-slot $ %{} 'CodeEntry
          :code $ quote $ defn db-resolve-task-slot (client req-id slot-key now-ms)
            fn-type $ Fn UnidClientConfig String String Number $ -> (Result TaskSlot UnidError)
            let
                find-q $ with-param
                  query-request (str req-id |-find-slot) "|from idempotency_slots\nfilter slot_key == $slot_key\ntake 1"
                  , |slot_key $ unid-text slot-key
              match (execute client find-q)
                (:err err) (Result :err err)
                (:ok resp)
                  match
                    .first $ :rows resp
                    (:some row)
                      match (row-safe-int row |entity_id)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok eid)
                          match (row-safe-int row |created_at_ms)
                            (:err msg)
                              Result :err $ decode-err msg
                            (:ok cms)
                              Result :ok $ TaskSlot :entity-id eid :created-at-ms cms
                    (:none)
                      match (db-next-task-id client req-id)
                        (:err err) (Result :err err)
                        (:ok next-id)
                          let
                              slot-row $ unid-record $ {}
                                |slot_key $ unid-text slot-key
                                |entity_id $ unid-int next-id
                                |created_at_ms $ unid-int now-ms
                              ins-q $ with-param
                                query-request (str req-id |-ins-slot) "|insert idempotency_slots $row"
                                , |row slot-row
                            match (execute client ins-q)
                              (:err err) (Result :err err)
                              (:ok _)
                                Result :ok $ TaskSlot :entity-id next-id :created-at-ms now-ms
          :schema $ quote $ Fn UnidClientConfig String String Number
            -> $ Result TaskSlot UnidError
        'db-start-task $ %{} 'CodeEntry
          :code $ quote $ defn db-start-task (client req-id task-id owner-email worker)
            fn-type $ Fn UnidClientConfig String Number String String $ ->
              Result (Option TaskRecord) UnidError
            let
                sql "|update tasks\nfilter id == $id && owner_email == $owner\nfilter match state {\n  Pending => true\n  Running {..} => true\n  _ => false\n}\nset state = match state {\n  Pending => Running {attempt: 1, worker: $worker}\n  Running {attempt, ..} => Running {attempt: attempt + 1, worker: $worker}\n  current => current\n}\nreturning"
                q0 $ query-request (str req-id |-start-task) sql
                q1 $ with-param q0 |id $ unid-int task-id
                q2 $ with-param q1 |owner $ unid-text owner-email
                q $ with-param q2 |worker $ unid-text worker
              match (execute client q)
                (:err err) (Result :err err)
                (:ok resp)
                  match
                    .first $ :rows resp
                    (:none) (Result :ok None)
                    (:some row)
                      match (decode-task-row row)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok task)
                          Result :ok $ Some task
          :schema $ quote $ Fn UnidClientConfig String Number String String
            -> $ Result (Option TaskRecord) UnidError
        'db-sweep-expired $ %{} 'CodeEntry
          :code $ quote $ defn db-sweep-expired (client req-id run-key now-ms)
            fn-type $ Fn UnidClientConfig String String Number $ -> (Result SweepResult UnidError)
            let
                find-q $ with-param
                  query-request (str req-id |-find-cron) "|from cron_runs\nfilter run_key == $run_key\ntake 1"
                  , |run_key $ unid-text run-key
                idem-key $ str |cron: run-key
              match (execute client find-q)
                (:err err) (Result :err err)
                (:ok find-resp)
                  match
                    .first $ :rows find-resp
                    (:some existing-row)
                      match (decode-cron-run-row existing-row)
                        (:err msg)
                          Result :err $ decode-err msg
                        (:ok prev)
                          let
                              replay-q0 $ with-param
                                query-request (str req-id |-replay-cron) "|insert cron_runs $row\nreturning"
                                , |row $ encode-cron-run-row prev
                              replay-q $ with-idempotency-key replay-q0 idem-key
                            match (execute client replay-q)
                              (:err err) (Result :err err)
                              (:ok replay-resp)
                                Result :ok $ SweepResult :run-key run-key :swept (:swept-count prev) :replayed $ extract-replayed replay-resp
                    (:none)
                      let
                          sweep-sql "|update tasks\nfilter match state {\n  Pending => true\n  _ => false\n}\nfilter match due_at_ms {\n  Some(due) => due <= $now_ms\n  None => false\n}\nset state = match state {\n  Pending => Expired {expired_at_ms: $now_ms}\n  current => current\n}\nreturning {id}"
                          sweep-q $ with-param
                            query-request (str req-id |-sweep-tasks) sweep-sql
                            , |now_ms $ unid-int now-ms
                        match (execute client sweep-q)
                          (:err err) (Result :err err)
                          (:ok sweep-resp)
                            let
                                swept-cnt $ .len $ :rows sweep-resp
                                rec $ CronRunRecord :run-key run-key :swept-count swept-cnt :ran-at-ms now-ms
                                ins-q0 $ with-param
                                  query-request (str req-id |-ins-cron) "|insert cron_runs $row\nreturning"
                                  , |row $ encode-cron-run-row rec
                                ins-q $ with-idempotency-key ins-q0 idem-key
                              match (execute client ins-q)
                                (:err err) (Result :err err)
                                (:ok ins-resp)
                                  Result :ok $ SweepResult :run-key run-key :swept swept-cnt :replayed $ extract-replayed ins-resp
          :schema $ quote $ Fn UnidClientConfig String String Number
            -> $ Result SweepResult UnidError
        'decode-err $ %{} 'CodeEntry
          :code $ quote $ defn decode-err (msg)
            fn-type $ Fn String $ -> UnidError
            unid-error |E_DECODE msg
          :schema $ quote $ Fn String (-> UnidError)
        'decode-task-rows-loop $ %{} 'CodeEntry
          :code $ quote $ defn decode-task-rows-loop (rows idx total acc)
            fn-type $ Fn
              List $ Map String UnidValue
              , Number Number (List TaskRecord)
                -> $ Result (List TaskRecord) UnidError
            if (>= idx total) (Result :ok acc)
              match (.get rows idx)
                (:none)
                  Result :err $ decode-err "|unexpected missing row index"
                (:some row)
                  match (decode-task-row row)
                    (:err msg)
                      Result :err $ decode-err msg
                    (:ok task)
                      recur rows (+ idx 1) total $ .append acc task
          :schema $ quote $ Fn
            List $ Map String UnidValue
            , Number Number (List TaskRecord)
              -> $ Result (List TaskRecord) UnidError
        'extract-replayed $ %{} 'CodeEntry
          :code $ quote $ defn extract-replayed (resp)
            fn-type $ Fn UnidResponse $ -> Bool
            match (:idempotency resp)
              (:none) false
              (:some info) (:replayed info)
          :schema $ quote $ Fn UnidResponse (-> Bool)
        'unid-client $ %{} 'CodeEntry
          :code $ quote $ defn unid-client (cfg)
            fn-type $ Fn AppConfig $ -> UnidClientConfig
            with-bearer-token (default-client-config) (:unionid-token cfg)
          :schema $ quote $ Fn AppConfig (-> UnidClientConfig)
        'unid-error->api-error $ %{} 'CodeEntry
          :code $ quote $ defn unid-error->api-error (err req-id)
            fn-type $ Fn UnidError String $ -> ApiError
            let
                code $ :code err
                msg $ :message err
                base $ cond
                    or (= code |E_CONSTRAINT) (= code |E_IDEMPOTENCY_CONFLICT)
                    conflict-error msg
                  (or (= code |E_CURSOR) (or (= code |E_CURSOR_SCHEMA) (or (= code |E_TYPE) (or (= code |E_LIMIT) (= code |E_QUERY)))))
                    bad-request msg
                  true $ bad-gateway $ str code "|: " msg
              with-error-request-id base req-id
          :schema $ quote $ Fn UnidError String (-> ApiError)
          :tests $ [] $ %{} 'TestEntry (:name |maps-constraint-and-cursor-codes)
            :code $ quote $ do
              assert= 409 $ :status $ wasi.app.db/unid-error->api-error (unid-error |E_CONSTRAINT "|duplicate email") |r1
              assert= 409 $ :status $ wasi.app.db/unid-error->api-error (unid-error |E_IDEMPOTENCY_CONFLICT "|payload mismatch") |r2
              assert= 400 $ :status $ wasi.app.db/unid-error->api-error (unid-error |E_CURSOR "|bad cursor") |r3
              assert= 502 $ :status $ wasi.app.db/unid-error->api-error (unid-error |E_UPSTREAM_CONNECT |refused) |r4
            :tags $ #{} :pure
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.db $ :require
          calcit.std.hash.wit :refer $ sha256
          calcit.web.http :refer $ ApiError bad-gateway bad-request with-error-request-id
          unionid.protocol :refer $ HealthStatus PageInfo PageSpec UnidError UnidResponse query-request unid-error with-idempotency-key with-page with-param
          unionid.wasi :refer $ UnidClientConfig default-client-config execute health with-bearer-token
          unionid.wire :refer $ UnidValue row-safe-int row-text unid-int unid-record unid-text
          wasi.app.config :refer $ AppConfig
          wasi.app.domain :refer $ AdminSummary CronRunRecord SweepResult TaskCreateResult TaskPageResult TaskRecord TaskSlot UserRecord conflict-error decode-cron-run-row decode-opt-int-col decode-task-row decode-user-row encode-cron-run-row encode-new-task-row encode-user-row
    'wasi.app.domain $ %{} 'FileEntry
      :defs $ {}
        'AdminSummary $ %{} 'CodeEntry
          :code $ quote $ defstruct AdminSummary (:users-total Number) (:tasks-pending Number) (:tasks-running Number) (:tasks-done Number) (:tasks-expired Number) (:cron-runs-total Number) (:cron-swept-total Number)
          :schema $ quote StructDef
        'CronRunRecord $ %{} 'CodeEntry
          :code $ quote $ defstruct CronRunRecord (:run-key String) (:swept-count Number) (:ran-at-ms Number)
          :schema $ quote StructDef
        'SweepResult $ %{} 'CodeEntry
          :code $ quote $ defstruct SweepResult (:run-key String) (:swept Number) (:replayed Bool)
          :schema $ quote StructDef
        'TaskCreateResult $ %{} 'CodeEntry
          :code $ quote $ defstruct TaskCreateResult (:task TaskRecord) (:replayed Bool)
          :schema $ quote StructDef
        'TaskPageResult $ %{} 'CodeEntry
          :code $ quote $ defstruct TaskPageResult
            :items $ List TaskRecord
            :page PageInfo
          :schema $ quote StructDef
        'TaskRecord $ %{} 'CodeEntry
          :code $ quote $ defstruct TaskRecord (:id Number) (:owner-email String) (:title String) (:state TaskState)
            :due-at-ms $ Option Number
            :created-at-ms Number
          :schema $ quote StructDef
        'TaskSlot $ %{} 'CodeEntry
          :code $ quote $ defstruct TaskSlot (:entity-id Number) (:created-at-ms Number)
          :schema $ quote StructDef
        'TaskState $ %{} 'CodeEntry
          :code $ quote $ defenum TaskState (:pending) (:running Number String) (:done Number) (:expired Number)
          :schema $ quote EnumDef
        'UserRecord $ %{} 'CodeEntry
          :code $ quote $ defstruct UserRecord (:id Number) (:email String) (:password-hash String) (:role UserRole) (:created-at-ms Number)
          :schema $ quote StructDef
        'UserRole $ %{} 'CodeEntry
          :code $ quote $ defenum UserRole (:user) (:admin)
          :schema $ quote EnumDef
        'admin-summary->json $ %{} 'CodeEntry
          :code $ quote $ defn admin-summary->json (s)
            fn-type $ Fn AdminSummary $ -> JsonValue
            JsonValue :object $ {}
              |ok $ JsonValue :bool true
              |users_total $ JsonValue :number $ :users-total s
              |tasks_by_state $ JsonValue :object $ {}
                |Pending $ JsonValue :number $ :tasks-pending s
                |Running $ JsonValue :number $ :tasks-running s
                |Done $ JsonValue :number $ :tasks-done s
                |Expired $ JsonValue :number $ :tasks-expired s
              |cron_runs $ JsonValue :object $ {}
                |total_runs $ JsonValue :number $ :cron-runs-total s
                |total_swept $ JsonValue :number $ :cron-swept-total s
          :schema $ quote $ Fn AdminSummary (-> JsonValue)
        'conflict-error $ %{} 'CodeEntry
          :code $ quote $ defn conflict-error (message)
            fn-type $ Fn String $ -> ApiError
            ApiError :status (assert-type 409 UInt16) :code |conflict :message message :request-id None
          :schema $ quote $ Fn String (-> ApiError)
        'decode-cron-run-row $ %{} 'CodeEntry
          :code $ quote $ defn decode-cron-run-row (row)
            fn-type $ Fn (Map String UnidValue)
              -> $ Result CronRunRecord String
            match (row-text row |run_key)
              (:err msg) (Result :err msg)
              (:ok rk)
                match (row-safe-int row |swept_count)
                  (:err msg) (Result :err msg)
                  (:ok sc)
                    match (row-safe-int row |ran_at_ms)
                      (:err msg) (Result :err msg)
                      (:ok ts)
                        Result :ok $ CronRunRecord :run-key rk :swept-count sc :ran-at-ms ts
          :schema $ quote $ Fn (Map String UnidValue)
            -> $ Result CronRunRecord String
        'decode-opt-int-col $ %{} 'CodeEntry
          :code $ quote $ defn decode-opt-int-col (row col)
            fn-type $ Fn (Map String UnidValue) String $ ->
              Result (Option Number) String
            match (row-option row col)
              (:err msg) (Result :err msg)
              (:ok opt-val)
                match opt-val
                  (:none) (Result :ok None)
                  (:some inner)
                    let
                        tmp $ {} $ |v inner
                      match (row-safe-int tmp |v)
                        (:err msg) (Result :err msg)
                        (:ok n)
                          Result :ok $ Some n
          :schema $ quote $ Fn (Map String UnidValue) String
            -> $ Result (Option Number) String
        'decode-task-row $ %{} 'CodeEntry
          :code $ quote $ defn decode-task-row (row)
            fn-type $ Fn (Map String UnidValue)
              -> $ Result TaskRecord String
            match (row-safe-int row |id)
              (:err msg) (Result :err msg)
              (:ok task-id)
                match (row-text row |owner_email)
                  (:err msg) (Result :err msg)
                  (:ok owner)
                    match (row-text row |title)
                      (:err msg) (Result :err msg)
                      (:ok title)
                        match (row-variant row |state)
                          (:err msg) (Result :err msg)
                          (:ok state-var)
                            match (decode-task-state state-var)
                              (:err msg) (Result :err msg)
                              (:ok st)
                                match (decode-opt-int-col row |due_at_ms)
                                  (:err msg) (Result :err msg)
                                  (:ok due-opt)
                                    match (row-safe-int row |created_at_ms)
                                      (:err msg) (Result :err msg)
                                      (:ok created-ms)
                                        Result :ok $ TaskRecord :id task-id :owner-email owner :title title :state st :due-at-ms due-opt :created-at-ms created-ms
          :schema $ quote $ Fn (Map String UnidValue)
            -> $ Result TaskRecord String
          :tests $ [] $ %{} 'TestEntry (:name |adt-variants-and-option-roundtrip)
            :code $ quote $ let
                running-var $ UnidValue :named |9 $ UnidValue :variant |Running |4
                  [] $ unid-record $ {}
                    |attempt $ unid-int 2
                    |worker $ unid-text |spin-worker
                row $ {}
                  |id $ unid-int 42
                  |owner_email $ unid-text |alice@example.com
                  |title $ unid-text "|Ship WASI backend"
                  |state running-var
                  |due_at_ms $ unid-some $ unid-int 1700005000
                  |created_at_ms $ unid-int 1700000000
              match (wasi.app.domain/decode-task-row row)
                (:err msg) (raise msg)
                (:ok task)
                  do
                    assert= 42 $ :id task
                    assert= (wasi.app.domain/TaskState :running 2 |spin-worker) (:state task)
                    assert= (Some 1700005000) (:due-at-ms task)
            :tags $ #{} :pure
        'decode-task-state $ %{} 'CodeEntry
          :code $ quote $ defn decode-task-state (variant)
            fn-type $ Fn UnidVariant $ -> (Result TaskState String)
            let
                vname $ :name variant
              cond
                  = vname |Pending
                  Result :ok $ TaskState :pending
                (= vname |Running)
                  match (variant-record-arg variant)
                    (:err msg) (Result :err msg)
                    (:ok fields)
                      match (row-safe-int fields |attempt)
                        (:err msg) (Result :err msg)
                        (:ok attempt)
                          match (row-text fields |worker)
                            (:err msg) (Result :err msg)
                            (:ok worker)
                              Result :ok $ TaskState :running attempt worker
                (= vname |Done)
                  match (variant-record-arg variant)
                    (:err msg) (Result :err msg)
                    (:ok fields)
                      match (row-safe-int fields |completed_at_ms)
                        (:err msg) (Result :err msg)
                        (:ok ts)
                          Result :ok $ TaskState :done ts
                (= vname |Expired)
                  match (variant-record-arg variant)
                    (:err msg) (Result :err msg)
                    (:ok fields)
                      match (row-safe-int fields |expired_at_ms)
                        (:err msg) (Result :err msg)
                        (:ok ts)
                          Result :ok $ TaskState :expired ts
                true $ Result :err $ str "|unknown TaskState variant: " vname
          :schema $ quote $ Fn UnidVariant
            -> $ Result TaskState String
        'decode-user-row $ %{} 'CodeEntry
          :code $ quote $ defn decode-user-row (row)
            fn-type $ Fn (Map String UnidValue)
              -> $ Result UserRecord String
            match (row-safe-int row |id)
              (:err msg) (Result :err msg)
              (:ok uid)
                match (row-text row |email)
                  (:err msg) (Result :err msg)
                  (:ok email)
                    match (row-text row |password_hash)
                      (:err msg) (Result :err msg)
                      (:ok phc)
                        match (row-text row |role)
                          (:err msg) (Result :err msg)
                          (:ok role-str)
                            match (parse-user-role role-str)
                              (:err msg) (Result :err msg)
                              (:ok role)
                                match (row-safe-int row |created_at_ms)
                                  (:err msg) (Result :err msg)
                                  (:ok created-ms)
                                    Result :ok $ UserRecord :id uid :email email :password-hash phc :role role :created-at-ms created-ms
          :schema $ quote $ Fn (Map String UnidValue)
            -> $ Result UserRecord String
        'encode-cron-run-row $ %{} 'CodeEntry
          :code $ quote $ defn encode-cron-run-row (rec)
            fn-type $ Fn CronRunRecord $ -> UnidValue
            unid-record $ {}
              |run_key $ unid-text $ :run-key rec
              |swept_count $ unid-int $ :swept-count rec
              |ran_at_ms $ unid-int $ :ran-at-ms rec
          :schema $ quote $ Fn CronRunRecord (-> UnidValue)
        'encode-new-task-row $ %{} 'CodeEntry
          :code $ quote $ defn encode-new-task-row (task-id owner-email title due-opt created-ms)
            fn-type $ Fn Number String String (Option Number) Number $ -> UnidValue
            let
                due-val $ match due-opt
                  (:none) (unid-none)
                  (:some due-ms)
                    unid-some $ unid-int due-ms
              unid-record $ {}
                |id $ unid-int task-id
                |owner_email $ unid-text owner-email
                |title $ unid-text title
                |state $ unid-unit-variant |Pending
                |due_at_ms due-val
                |created_at_ms $ unid-int created-ms
          :schema $ quote $ Fn Number String String (Option Number) Number (-> UnidValue)
        'encode-user-row $ %{} 'CodeEntry
          :code $ quote $ defn encode-user-row (user)
            fn-type $ Fn UserRecord $ -> UnidValue
            unid-record $ {}
              |id $ unid-int $ :id user
              |email $ unid-text $ :email user
              |password_hash $ unid-text $ :password-hash user
              |role $ unid-text $ role->string (:role user)
              |created_at_ms $ unid-int $ :created-at-ms user
          :schema $ quote $ Fn UserRecord (-> UnidValue)
        'expect-json-object $ %{} 'CodeEntry
          :code $ quote $ defn expect-json-object (doc)
            fn-type $ Fn JsonValue $ ->
              Result (Map String JsonValue) String
            match doc
              (:object obj) (Result :ok obj)
              _ $ Result :err "|expected JSON object body"
          :schema $ quote $ Fn JsonValue
            -> $ Result (Map String JsonValue) String
        'has-whitespace-loop $ %{} 'CodeEntry
          :code $ quote $ defn has-whitespace-loop (s idx total)
            fn-type $ Fn String Number Number $ -> Bool
            if (>= idx total) false $ let
                ch $ .unwrap-or (.get s idx) "| "
                code $ .get-char-code ch
              if
                or (<= code 32) (= code 127)
                , true $ recur s (+ idx 1) total
          :schema $ quote $ Fn String Number Number (-> Bool)
        'json-opt-int $ %{} 'CodeEntry
          :code $ quote $ defn json-opt-int (obj key)
            fn-type $ Fn (Map String JsonValue) String $ ->
              Result (Option Number) String
            match (.get obj key)
              (:none) (Result :ok None)
              (:some v)
                match v
                  (:null) (Result :ok None)
                  (:number n)
                    if
                      = (floor n) n
                      Result :ok $ Some n
                      Result :err $ str "|field '" key "|' must be an integer"
                  _ $ Result :err $ str "|field '" key "|' must be an integer or null"
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result (Option Number) String
        'json-opt-string $ %{} 'CodeEntry
          :code $ quote $ defn json-opt-string (obj key)
            fn-type $ Fn (Map String JsonValue) String $ ->
              Result (Option String) String
            match (.get obj key)
              (:none) (Result :ok None)
              (:some v)
                match v
                  (:null) (Result :ok None)
                  (:string s)
                    Result :ok $ Some s
                  _ $ Result :err $ str "|field '" key "|' must be a string"
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result (Option String) String
        'json-req-string $ %{} 'CodeEntry
          :code $ quote $ defn json-req-string (obj key)
            fn-type $ Fn (Map String JsonValue) String $ -> (Result String String)
            match (json-opt-string obj key)
              (:err msg) (Result :err msg)
              (:ok opt)
                match opt
                  (:none)
                    Result :err $ str "|missing required string field '" key |'
                  (:some s) (Result :ok s)
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result String String
        'normalize-email $ %{} 'CodeEntry
          :code $ quote $ defn normalize-email (raw)
            fn-type $ Fn String $ -> (Result String String)
            let
                cleaned $ ascii-lower $ .trim raw "| "
                n $ .len cleaned
              if
                or (= n 0) (> n 254)
                Result :err "|email must be between 1 and 254 characters"
                if (has-whitespace-loop cleaned 0 n)
                  Result :err "|email must not contain spaces or control characters"
                  let
                      parts $ .split cleaned |@
                    if
                      not= (.len parts) 2
                      Result :err "|email must contain a single '@' separator"
                      let
                          local-part $ .unwrap-or (.get parts 0) |
                          domain-part $ .unwrap-or (.get parts 1) |
                        if
                          or (.empty? local-part) (.empty? domain-part)
                          Result :err "|email local part and domain must be non-empty"
                          if
                            or
                              not $ .includes? domain-part |.
                              or (.starts-with? domain-part |.) (.ends-with? domain-part |.)
                            Result :err "|email domain must contain a valid '.' separator"
                            Result :ok cleaned
          :schema $ quote $ Fn String
            -> $ Result String String
          :tests $ [] $ %{} 'TestEntry (:name |email-normalization-and-rejection)
            :code $ quote $ do
              assert= (Result :ok |alice@example.com) (wasi.app.domain/normalize-email "|  Alice@Example.COM ")
              assert= true $ .err? $ wasi.app.domain/normalize-email |not-an-email
              assert= true $ .err? $ wasi.app.domain/normalize-email "|bad email@example.com"
              assert= true $ .err? $ wasi.app.domain/normalize-email |alice@localhost
            :tags $ #{} :pure
        'parse-user-role $ %{} 'CodeEntry
          :code $ quote $ defn parse-user-role (raw)
            fn-type $ Fn String $ -> (Result UserRole String)
            let
                s $ ascii-lower $ .trim raw "| "
              cond
                  = s |user
                  Result :ok $ UserRole :user
                (= s |admin)
                  Result :ok $ UserRole :admin
                true $ Result :err $ str "|invalid user role '" raw "|' (expected 'user' or 'admin')"
          :schema $ quote $ Fn String
            -> $ Result UserRole String
        'principal->public-json $ %{} 'CodeEntry
          :code $ quote $ defn principal->public-json (principal)
            fn-type $ Fn AuthPrincipal $ -> JsonValue
            let
                roles-jv $ .map (:roles principal)
                  fn (r)
                    fn-type $ Fn String $ -> JsonValue
                    JsonValue :string r
              JsonValue :object $ {}
                |subject $ JsonValue :string $ :subject principal
                |roles $ JsonValue :array roles-jv
                |issued_at_ms $ JsonValue :number $ :issued-at-ms principal
                |expires_at_ms $ JsonValue :number $ :expires-at-ms principal
                |session_id $ JsonValue :string $ :session-id principal
          :schema $ quote $ Fn AuthPrincipal (-> JsonValue)
        'role->roles-list $ %{} 'CodeEntry
          :code $ quote $ defn role->roles-list (role)
            fn-type $ Fn UserRole $ -> (List String)
            match role
              (:user) ([] |user)
              (:admin) ([] |user |admin)
          :schema $ quote $ Fn UserRole
            -> $ List String
        'role->string $ %{} 'CodeEntry
          :code $ quote $ defn role->string (role)
            fn-type $ Fn UserRole $ -> String
            match role
              (:user) |user
              (:admin) |admin
          :schema $ quote $ Fn UserRole (-> String)
        'task->json $ %{} 'CodeEntry
          :code $ quote $ defn task->json (task)
            fn-type $ Fn TaskRecord $ -> JsonValue
            let
                due-jv $ match (:due-at-ms task)
                  (:none) (JsonValue :null)
                  (:some due-ms) (JsonValue :number due-ms)
              JsonValue :object $ {}
                |id $ JsonValue :number $ :id task
                |owner_email $ JsonValue :string $ :owner-email task
                |title $ JsonValue :string $ :title task
                |state $ task-state->json $ :state task
                |due_at_ms due-jv
                |created_at_ms $ JsonValue :number $ :created-at-ms task
          :schema $ quote $ Fn TaskRecord (-> JsonValue)
        'task-state->json $ %{} 'CodeEntry
          :code $ quote $ defn task-state->json (st)
            fn-type $ Fn TaskState $ -> JsonValue
            match st
              (:pending)
                JsonValue :object $ {} $ |tag (JsonValue :string |Pending)
              (:running attempt worker)
                JsonValue :object $ {}
                  |tag $ JsonValue :string |Running
                  |attempt $ JsonValue :number attempt
                  |worker $ JsonValue :string worker
              (:done completed-ms)
                JsonValue :object $ {}
                  |tag $ JsonValue :string |Done
                  |completed_at_ms $ JsonValue :number completed-ms
              (:expired expired-ms)
                JsonValue :object $ {}
                  |tag $ JsonValue :string |Expired
                  |expired_at_ms $ JsonValue :number expired-ms
          :schema $ quote $ Fn TaskState (-> JsonValue)
        'user->public-json $ %{} 'CodeEntry
          :code $ quote $ defn user->public-json (user)
            fn-type $ Fn UserRecord $ -> JsonValue
            JsonValue :object $ {}
              |id $ JsonValue :number $ :id user
              |email $ JsonValue :string $ :email user
              |role $ JsonValue :string $ role->string (:role user)
              |created_at_ms $ JsonValue :number $ :created-at-ms user
          :schema $ quote $ Fn UserRecord (-> JsonValue)
        'variant-record-arg $ %{} 'CodeEntry
          :code $ quote $ defn variant-record-arg (variant)
            fn-type $ Fn UnidVariant $ ->
              Result (Map String UnidValue) String
            let
                args $ :args variant
              if
                not= (.len args) 1
                Result :err $ str "|expected 1 record payload argument on variant " $ :name variant
                match (.get args 0)
                  (:none) (Result :err "|missing variant argument")
                  (:some arg0)
                    match (unwrap-named arg0)
                      (:record fields) (Result :ok fields)
                      _ $ Result :err $ str "|variant " (:name variant) "| payload is not a record"
          :schema $ quote $ Fn UnidVariant
            -> $ Result (Map String UnidValue) String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.domain $ :require
          calcit.web.auth :refer $ AuthPrincipal
          calcit.web.http :refer $ ApiError ascii-lower
          unionid.protocol :refer $ PageInfo
          unionid.wire :refer $ UnidValue UnidVariant row-option row-safe-int row-text row-variant unid-int unid-none unid-record unid-some unid-text unid-unit-variant unwrap-named
    'wasi.app.http $ %{} 'FileEntry
      :defs $ {}
        'admin-bootstrap-allowed? $ %{} 'CodeEntry
          :code $ quote $ defn admin-bootstrap-allowed? (cfg ctx)
            fn-type $ Fn AppConfig WebContext
              -> $ Result Bool HttpResponse
              :features :io
            let
                header-match? $ match (:bootstrap-admin-secret cfg)
                  (:none) false
                  (:some expected)
                    match
                      header (:request ctx) |x-bootstrap-admin
                      (:none) false
                      (:some provided) (verify-shared-secret expected provided)
              if header-match? (Result :ok true)
                match
                  db-count-users (unid-client cfg) (:request-id ctx)
                  (:err err)
                    Result :err $ error-response $ unid-error->api-error err (:request-id ctx)
                  (:ok total)
                    Result :ok $ = total 0
          :schema $ quote $ Fn AppConfig WebContext
            -> $ Result Bool HttpResponse
            :features :io
        'app-middlewares $ %{} 'CodeEntry
          :code $ quote $ defn app-middlewares ()
            fn-type $ Fn $ ->
              List $ Fn WebContext
                Fn WebContext (-> HttpResponse) (:features :io)
                -> HttpResponse
                :features :io
            let
                cors-cfg $ CorsConfig :allowed-origins ([] |http://127.0.0.1:8080 |http://localhost:8080) :allowed-methods ([] |GET |POST |OPTIONS) :allowed-headers ([] |Authorization |Content-Type |Idempotency-Key |X-Request-Id |X-Cron-Secret |X-Cron-Run-Key |X-Bootstrap-Admin) :exposed-headers ([] |X-Request-Id |ETag) :allow-credentials true :max-age-seconds 600
              [] (cors-middleware cors-cfg) security-headers-middleware
          :schema $ quote $ Fn
            -> $ List $ Fn WebContext
              Fn WebContext (-> HttpResponse) (:features :io)
              -> HttpResponse
              :features :io
            :features :io
        'app-routes $ %{} 'CodeEntry
          :code $ quote $ defn app-routes (cfg)
            fn-type $ Fn AppConfig $ -> (List Route)
            let
                auth-mw $ bearer-or-cookie-auth-middleware (:jwt-secret cfg) (:cookie-key cfg) (:cookie-name cfg)
                admin-mws $ [] auth-mw $ require-role-middleware |admin
                cron-mw $ cron-secret-middleware |x-cron-secret $ :cron-secret cfg
                public-routes $ []
                  Route :method (HttpMethod :get) :pattern |/health :handler $ make-health-handler cfg
                  Route :method (HttpMethod :post) :pattern |/api/auth/register :handler $ make-register-handler cfg
                  Route :method (HttpMethod :post) :pattern |/api/auth/login :handler $ make-login-handler cfg
                  Route :method (HttpMethod :post) :pattern |/api/auth/logout :handler $ make-logout-handler cfg
                authed-routes $ wrap-routes ([] auth-mw)
                  []
                    Route :method (HttpMethod :get) :pattern |/api/auth/me :handler $ make-me-handler cfg
                    Route :method (HttpMethod :post) :pattern |/api/tasks :handler $ make-create-task-handler cfg
                    Route :method (HttpMethod :get) :pattern |/api/tasks :handler $ make-list-tasks-handler cfg
                    Route :method (HttpMethod :post) :pattern |/api/tasks/:id/start :handler $ make-start-task-handler cfg
                    Route :method (HttpMethod :post) :pattern |/api/tasks/:id/complete :handler $ make-complete-task-handler cfg
                admin-routes $ wrap-routes admin-mws $ []
                  Route :method (HttpMethod :get) :pattern |/api/admin/summary :handler $ make-admin-summary-handler cfg
                cron-routes $ [] $ wrap-route cron-mw
                  Route :method (HttpMethod :post) :pattern |/_internal/cron/sweep-expired :handler $ make-cron-sweep-handler cfg
              .concat public-routes authed-routes admin-routes cron-routes
          :schema $ quote $ Fn AppConfig
            -> $ List Route
        'ctx-bad-request $ %{} 'CodeEntry
          :code $ quote $ defn ctx-bad-request (ctx msg)
            fn-type $ Fn WebContext String $ -> HttpResponse
            error-response $ with-error-request-id (bad-request msg) (:request-id ctx)
          :schema $ quote $ Fn WebContext String (-> HttpResponse)
        'ctx-conflict $ %{} 'CodeEntry
          :code $ quote $ defn ctx-conflict (ctx msg)
            fn-type $ Fn WebContext String $ -> HttpResponse
            error-response $ with-error-request-id (conflict-error msg) (:request-id ctx)
          :schema $ quote $ Fn WebContext String (-> HttpResponse)
        'ctx-forbidden $ %{} 'CodeEntry
          :code $ quote $ defn ctx-forbidden (ctx msg)
            fn-type $ Fn WebContext String $ -> HttpResponse
            error-response $ with-error-request-id (forbidden msg) (:request-id ctx)
          :schema $ quote $ Fn WebContext String (-> HttpResponse)
        'ctx-internal-error $ %{} 'CodeEntry
          :code $ quote $ defn ctx-internal-error (ctx msg)
            fn-type $ Fn WebContext String $ -> HttpResponse
            error-response $ with-error-request-id (internal-error msg) (:request-id ctx)
          :schema $ quote $ Fn WebContext String (-> HttpResponse)
        'ctx-not-found $ %{} 'CodeEntry
          :code $ quote $ defn ctx-not-found (ctx msg)
            fn-type $ Fn WebContext String $ -> HttpResponse
            error-response $ with-error-request-id (not-found msg) (:request-id ctx)
          :schema $ quote $ Fn WebContext String (-> HttpResponse)
        'ctx-unauthorized $ %{} 'CodeEntry
          :code $ quote $ defn ctx-unauthorized (ctx msg)
            fn-type $ Fn WebContext String $ -> HttpResponse
            error-response $ with-error-request-id (unauthorized msg) (:request-id ctx)
          :schema $ quote $ Fn WebContext String (-> HttpResponse)
        'extract-idempotency-header $ %{} 'CodeEntry
          :code $ quote $ defn extract-idempotency-header (req)
            fn-type $ Fn HttpRequest $ ->
              Result (Option String) String
            match (header req |idempotency-key)
              (:none) (Result :ok None)
              (:some raw)
                let
                    trimmed $ .trim raw "| "
                  if (.empty? trimmed) (Result :ok None)
                    if
                      > (.len trimmed) 128
                      Result :err "|Idempotency-Key header must not exceed 128 characters"
                      Result :ok $ Some trimmed
          :schema $ quote $ Fn HttpRequest
            -> $ Result (Option String) String
        'format-now-rfc3339 $ %{} 'CodeEntry
          :code $ quote $ defn format-now-rfc3339 (now-ms)
            fn-type $ Fn Number $ -> (Result String String)
            match (number->int64 now-ms)
              (:err msg) (Result :err msg)
              (:ok ts-i64) (to-rfc3339-utc ts-i64)
          :schema $ quote $ Fn Number
            -> $ Result String String
        'handle-request $ %{} 'CodeEntry
          :code $ quote $ defn handle-request (req)
            fn-type $ Fn HttpRequest
              -> $ Result HttpResponse String
              :features :env :io
            match (load-app-config)
              (:err msg)
                Result :ok $ error-response $ internal-error msg
              (:ok cfg)
                serve-http (app-middlewares) (app-routes cfg) req
          :schema $ quote $ Fn HttpRequest
            -> $ Result HttpResponse String
            :features :env :io
        'issue-auth-response $ %{} 'CodeEntry
          :code $ quote $ defn issue-auth-response (cfg ctx status user)
            fn-type $ Fn AppConfig WebContext UInt16 UserRecord (-> HttpResponse) (:features :io)
            let
                now-ms $ now-epoch-ms
                principal $ AuthPrincipal :subject (:email user) :roles
                  role->roles-list $ :role user
                  , :issued-at-ms now-ms :expires-at-ms (+ now-ms 86400000) :session-id $ :request-id ctx
              match
                sign-jwt-hs256 (:jwt-secret cfg) principal
                (:err msg)
                  ctx-internal-error ctx $ str "|JWT signing error: " msg
                (:ok jwt)
                  match
                    seal-session (:cookie-key cfg) (:cookie-name cfg) principal
                    (:err msg)
                      ctx-internal-error ctx $ str "|session seal error: " msg
                    (:ok sealed-sid)
                      let
                          cookie-hdr $ set-cookie-header (:cookie-name cfg) sealed-sid $ session-cookie-spec cfg
                          payload $ JsonValue :object $ {}
                            |ok $ JsonValue :bool true
                            |token $ JsonValue :string jwt
                            |user $ user->public-json user
                        with-header (json-response status payload) (:name cookie-hdr) (:value cookie-hdr)
          :schema $ quote $ Fn AppConfig WebContext UInt16 UserRecord (-> HttpResponse) (:features :io)
        'make-admin-summary-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-admin-summary-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              match
                db-admin-summary (unid-client cfg) (:request-id ctx)
                (:err err)
                  error-response $ unid-error->api-error err $ :request-id ctx
                (:ok summary)
                  ok-json $ admin-summary->json summary
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-complete-task-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-complete-task-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              match (:principal ctx)
                (:none) (ctx-unauthorized ctx "|authentication required")
                (:some principal)
                  match (parse-route-task-id ctx)
                    (:err msg) (ctx-bad-request ctx msg)
                    (:ok task-id)
                      let
                          client $ unid-client cfg
                        match
                          db-complete-task client (:request-id ctx) task-id (:subject principal) (now-epoch-ms)
                          (:err err)
                            error-response $ unid-error->api-error err $ :request-id ctx
                          (:ok updated-opt)
                            match updated-opt
                              (:some task)
                                ok-json $ JsonValue :object $ {}
                                  |ok $ JsonValue :bool true
                                  |task $ task->json task
                              (:none)
                                match
                                  db-find-owner-task client (:request-id ctx) task-id $ :subject principal
                                  (:err err)
                                    error-response $ unid-error->api-error err $ :request-id ctx
                                  (:ok existing-opt)
                                    match existing-opt
                                      (:none) (ctx-not-found ctx "|task not found")
                                      (:some _) (ctx-conflict ctx "|only Running tasks can transition to Done")
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-create-task-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-create-task-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              match (:principal ctx)
                (:none) (ctx-unauthorized ctx "|authentication required")
                (:some principal)
                  match
                    extract-idempotency-header $ :request ctx
                    (:err msg) (ctx-bad-request ctx msg)
                    (:ok idem-opt)
                      match
                        read-json-body (:request ctx) 16384
                        (:err api-err)
                          error-response $ with-error-request-id api-err $ :request-id ctx
                        (:ok doc)
                          match (expect-json-object doc)
                            (:err msg) (ctx-bad-request ctx msg)
                            (:ok obj)
                              match (json-req-string obj |title)
                                (:err msg) (ctx-bad-request ctx msg)
                                (:ok raw-title)
                                  let
                                      title $ .trim raw-title "| "
                                    if
                                      or (.empty? title)
                                        > (.len title) 200
                                      ctx-bad-request ctx "|title must be between 1 and 200 characters"
                                      match (json-opt-int obj |due_at_ms)
                                        (:err msg) (ctx-bad-request ctx msg)
                                        (:ok due-opt)
                                          match
                                            db-create-task (unid-client cfg) (:request-id ctx) (:subject principal) title due-opt idem-opt $ now-epoch-ms
                                            (:err err)
                                              error-response $ unid-error->api-error err $ :request-id ctx
                                            (:ok res)
                                              created-json $ JsonValue :object $ {}
                                                |ok $ JsonValue :bool true
                                                |replayed $ JsonValue :bool $ :replayed res
                                                |task $ task->json $ :task res
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-cron-sweep-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-cron-sweep-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              let
                  now-ms $ now-epoch-ms
                  run-key $ resolve-cron-run-key (:request ctx) now-ms
                match
                  db-sweep-expired (unid-client cfg) (:request-id ctx) run-key now-ms
                  (:err err)
                    error-response $ unid-error->api-error err $ :request-id ctx
                  (:ok res)
                    ok-json $ JsonValue :object $ {}
                      |ok $ JsonValue :bool true
                      |run_key $ JsonValue :string $ :run-key res
                      |swept $ JsonValue :number $ :swept res
                      |replayed $ JsonValue :bool $ :replayed res
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-health-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-health-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              match
                db-health $ unid-client cfg
                (:err err)
                  error-response $ unid-error->api-error err $ :request-id ctx
                (:ok st)
                  match
                    format-now-rfc3339 $ now-epoch-ms
                    (:err msg) (ctx-internal-error ctx msg)
                    (:ok rfc3339)
                      ok-json $ JsonValue :object $ {}
                        |ok $ JsonValue :bool $ :ok st
                        |service $ JsonValue :string |wasi-web-workflow
                        |db $ JsonValue :object $ {}
                          |ok $ JsonValue :bool $ :ok st
                          |read_only $ JsonValue :bool $ :read-only st
                        |timestamp_rfc3339 $ JsonValue :string rfc3339
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-list-tasks-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-list-tasks-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              match (:principal ctx)
                (:none) (ctx-unauthorized ctx "|authentication required")
                (:some principal)
                  match (parse-task-page-spec ctx)
                    (:err msg) (ctx-bad-request ctx msg)
                    (:ok spec)
                      match
                        db-list-tasks-page (unid-client cfg) (:request-id ctx) (:subject principal) spec
                        (:err err)
                          error-response $ unid-error->api-error err $ :request-id ctx
                        (:ok page-res)
                          let
                              items-jv $ .map (:items page-res)
                                fn (t) (task->json t)
                              pg $ :page page-res
                              next-cur-jv $ match (:next-cursor pg)
                                (:none) (JsonValue :null)
                                (:some cur) (JsonValue :string cur)
                              payload $ JsonValue :object $ {}
                                |ok $ JsonValue :bool true
                                |items $ JsonValue :array items-jv
                                |next_cursor next-cur-jv
                                |has_more $ JsonValue :bool $ :has-more pg
                              etag-tok $ sha256 $ .to-json payload
                            if
                              etag-matches? (:request ctx) etag-tok
                              not-modified-response etag-tok
                              with-header (ok-json payload) |ETag $ format-etag-header etag-tok
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-login-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-login-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              match
                read-json-body (:request ctx) 16384
                (:err api-err)
                  error-response $ with-error-request-id api-err $ :request-id ctx
                (:ok doc)
                  match (expect-json-object doc)
                    (:err msg) (ctx-bad-request ctx msg)
                    (:ok obj)
                      match (json-req-string obj |email)
                        (:err msg) (ctx-bad-request ctx msg)
                        (:ok raw-email)
                          match (json-req-string obj |password)
                            (:err msg) (ctx-bad-request ctx msg)
                            (:ok password)
                              match (normalize-email raw-email)
                                (:err _) (ctx-unauthorized ctx "|invalid email or password")
                                (:ok email)
                                  match
                                    db-find-user-by-email (unid-client cfg) (:request-id ctx) email
                                    (:err err)
                                      error-response $ unid-error->api-error err $ :request-id ctx
                                    (:ok user-opt)
                                      match user-opt
                                        (:none) (ctx-unauthorized ctx "|invalid email or password")
                                        (:some user)
                                          match
                                            verify-password password $ :password-hash user
                                            (:err _) (ctx-unauthorized ctx "|invalid email or password")
                                            (:ok matched?)
                                              if (not matched?) (ctx-unauthorized ctx "|invalid email or password")
                                                issue-auth-response cfg ctx (assert-type 200 UInt16) user
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-logout-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-logout-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              let
                  clr-hdr $ clear-cookie-header (:cookie-name cfg) (session-cookie-spec cfg)
                  body $ JsonValue :object $ {}
                    |ok $ JsonValue :bool true
                    |request_id $ JsonValue :string $ :request-id ctx
                with-header (ok-json body) (:name clr-hdr) (:value clr-hdr)
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-me-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-me-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              match (:principal ctx)
                (:none) (ctx-unauthorized ctx "|authentication required")
                (:some principal)
                  match
                    db-find-user-by-email (unid-client cfg) (:request-id ctx) (:subject principal)
                    (:err err)
                      error-response $ unid-error->api-error err $ :request-id ctx
                    (:ok user-opt)
                      match user-opt
                        (:none) (ctx-unauthorized ctx "|authenticated account not found")
                        (:some user)
                          ok-json $ JsonValue :object $ {}
                            |ok $ JsonValue :bool true
                            |principal $ principal->public-json principal
                            |user $ user->public-json user
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-register-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-register-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              match
                read-json-body (:request ctx) 16384
                (:err api-err)
                  error-response $ with-error-request-id api-err $ :request-id ctx
                (:ok doc)
                  match (expect-json-object doc)
                    (:err msg) (ctx-bad-request ctx msg)
                    (:ok obj)
                      match (json-req-string obj |email)
                        (:err msg) (ctx-bad-request ctx msg)
                        (:ok raw-email)
                          match (normalize-email raw-email)
                            (:err msg) (ctx-bad-request ctx msg)
                            (:ok email)
                              match (json-req-string obj |password)
                                (:err msg) (ctx-bad-request ctx msg)
                                (:ok password)
                                  if
                                    or
                                      < (.len password) 8
                                      > (.len password) 128
                                    ctx-bad-request ctx "|password must be between 8 and 128 characters"
                                    match (json-opt-string obj |role)
                                      (:err msg) (ctx-bad-request ctx msg)
                                      (:ok role-opt)
                                        let
                                            role-res $ match role-opt
                                              (:none)
                                                Result :ok $ UserRole :user
                                              (:some raw-role) (parse-user-role raw-role)
                                          match role-res
                                            (:err msg) (ctx-bad-request ctx msg)
                                            (:ok role)
                                              let
                                                  authz-res $ match role
                                                    (:user) (Result :ok true)
                                                    (:admin) (admin-bootstrap-allowed? cfg ctx)
                                                match authz-res
                                                  (:err resp) resp
                                                  (:ok allowed?)
                                                    if (not allowed?)
                                                      ctx-forbidden ctx "|admin registration requires valid X-Bootstrap-Admin header"
                                                      match (hash-password password)
                                                        (:err msg)
                                                          ctx-internal-error ctx $ str "|Argon2id error: " msg
                                                        (:ok phc)
                                                          let
                                                              client $ unid-client cfg
                                                            match
                                                              db-next-user-id client $ :request-id ctx
                                                              (:err err)
                                                                error-response $ unid-error->api-error err $ :request-id ctx
                                                              (:ok uid)
                                                                let
                                                                    user-rec $ UserRecord :id uid :email email :password-hash phc :role role :created-at-ms $ now-epoch-ms
                                                                  match
                                                                    db-insert-user client (:request-id ctx) user-rec
                                                                    (:err err)
                                                                      error-response $ unid-error->api-error err $ :request-id ctx
                                                                    (:ok saved-user)
                                                                      issue-auth-response cfg ctx (assert-type 201 UInt16) saved-user
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'make-start-task-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-start-task-handler (cfg)
            fn-type $ Fn AppConfig $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              match (:principal ctx)
                (:none) (ctx-unauthorized ctx "|authentication required")
                (:some principal)
                  match (parse-route-task-id ctx)
                    (:err msg) (ctx-bad-request ctx msg)
                    (:ok task-id)
                      match (parse-optional-worker ctx)
                        (:err resp) resp
                        (:ok worker)
                          let
                              client $ unid-client cfg
                            match
                              db-start-task client (:request-id ctx) task-id (:subject principal) worker
                              (:err err)
                                error-response $ unid-error->api-error err $ :request-id ctx
                              (:ok updated-opt)
                                match updated-opt
                                  (:some task)
                                    ok-json $ JsonValue :object $ {}
                                      |ok $ JsonValue :bool true
                                      |task $ task->json task
                                  (:none)
                                    match
                                      db-find-owner-task client (:request-id ctx) task-id $ :subject principal
                                      (:err err)
                                        error-response $ unid-error->api-error err $ :request-id ctx
                                      (:ok existing-opt)
                                        match existing-opt
                                          (:none) (ctx-not-found ctx "|task not found")
                                          (:some _)
                                            ctx-conflict ctx "|task cannot transition to Running from its current terminal state"
          :schema $ quote $ Fn AppConfig
            -> $ Fn WebContext (-> HttpResponse) (:features :io)
        'now-epoch-ms $ %{} 'CodeEntry
          :code $ quote $ defn now-epoch-ms ()
            fn-type $ Fn (-> Number) (:features :io)
            floor $ unix-time-ms
          :schema $ quote $ Fn (-> Number) (:features :io)
        'parse-optional-worker $ %{} 'CodeEntry
          :code $ quote $ defn parse-optional-worker (ctx)
            fn-type $ Fn WebContext $ -> (Result String HttpResponse)
            match
              read-body-text (:request ctx) 4096
              (:err api-err)
                Result :err $ error-response $ with-error-request-id api-err (:request-id ctx)
              (:ok raw-body)
                let
                    trimmed $ .trim raw-body
                  if (.empty? trimmed) (Result :ok |wasi-worker)
                    match
                      read-json-body (:request ctx) 4096
                      (:err api-err)
                        Result :err $ error-response $ with-error-request-id api-err (:request-id ctx)
                      (:ok doc)
                        match (expect-json-object doc)
                          (:err msg)
                            Result :err $ ctx-bad-request ctx msg
                          (:ok obj)
                            match (json-opt-string obj |worker)
                              (:err msg)
                                Result :err $ ctx-bad-request ctx msg
                              (:ok w-opt)
                                match w-opt
                                  (:none) (Result :ok |wasi-worker)
                                  (:some w)
                                    let
                                        cw $ .trim w "| "
                                      if (.empty? cw) (Result :ok |wasi-worker) (Result :ok cw)
          :schema $ quote $ Fn WebContext
            -> $ Result String HttpResponse
          :tests $ [] $ %{} 'TestEntry (:name |empty-and-json-worker-body)
            :code $ quote $ let
                req-empty $ HttpRequest :method (HttpMethod :post) :path |/api/tasks/1/start :headers ([]) :body $ HttpBody :empty
                ctx-empty $ WebContext :request req-empty :method (HttpMethod :post) :path |/api/tasks/1/start :raw-query | :query ({}) :params ({}) :request-id |r1 :principal None
                req-json $ HttpRequest :method (HttpMethod :post) :path |/api/tasks/1/start :headers ([]) :body $ HttpBody :text "|{\"worker\":\"spin-node\"}\n"
                ctx-json $ WebContext :request req-json :method (HttpMethod :post) :path |/api/tasks/1/start :raw-query | :query ({}) :params ({}) :request-id |r2 :principal None
              assert= (Result :ok |wasi-worker) (wasi.app.http/parse-optional-worker ctx-empty)
              assert= (Result :ok |spin-node) (wasi.app.http/parse-optional-worker ctx-json)
            :tags $ #{} :pure
        'parse-route-task-id $ %{} 'CodeEntry
          :code $ quote $ defn parse-route-task-id (ctx)
            fn-type $ Fn WebContext $ -> (Result Number String)
            match (route-param ctx |id)
              (:none) (Result :err "|missing ':id' route parameter")
              (:some raw-id)
                match (parse-strict-int raw-id)
                  (:err msg)
                    Result :err $ str "|invalid task id: " msg
                  (:ok tid)
                    if (< tid 1) (Result :err "|task id must be a positive integer") (Result :ok tid)
          :schema $ quote $ Fn WebContext
            -> $ Result Number String
        'parse-task-page-spec $ %{} 'CodeEntry
          :code $ quote $ defn parse-task-page-spec (ctx)
            fn-type $ Fn WebContext $ -> (Result PageSpec String)
            match
              query-int (:query ctx) |limit
              (:err msg) (Result :err msg)
              (:ok limit-opt)
                let
                    limit $ .unwrap-or limit-opt 20
                  if
                    or (< limit 1) (> limit 100)
                    Result :err "|query parameter 'limit' must be between 1 and 100"
                    match
                      query-first (:query ctx) |cursor
                      (:none)
                        Result :ok $ page-forward limit
                      (:some raw-cur)
                        let
                            cur $ .trim raw-cur "| "
                          if (.empty? cur)
                            Result :ok $ page-forward limit
                            Result :ok $ page-after limit cur
          :schema $ quote $ Fn WebContext
            -> $ Result PageSpec String
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            fn-type $ Fn $ -> Unit
            , &unit
          :schema $ quote $ Fn (-> Unit)
        'resolve-cron-run-key $ %{} 'CodeEntry
          :code $ quote $ defn resolve-cron-run-key (req now-ms)
            fn-type $ Fn HttpRequest Number $ -> String
            match (header req |x-cron-run-key)
              (:none)
                str |sweep- $ floor $ / now-ms 60000
              (:some raw)
                let
                    trimmed $ .trim raw "| "
                  if (.empty? trimmed)
                    str |sweep- $ floor $ / now-ms 60000
                    , trimmed
          :schema $ quote $ Fn HttpRequest Number (-> String)
        'session-cookie-spec $ %{} 'CodeEntry
          :code $ quote $ defn session-cookie-spec (cfg)
            fn-type $ Fn AppConfig $ -> CookieSpec
            CookieSpec :path |/ :max-age (Some 604800) :http-only true :secure
              not $ :dev-mode cfg
              , :same-site $ SameSite :lax
          :schema $ quote $ Fn AppConfig (-> CookieSpec)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.http $ :require
          calcit.std.date.wit :refer $ to-rfc3339-utc
          calcit.std.hash.wit :refer $ sha256
          calcit.web.auth :refer $ AuthPrincipal hash-password seal-session sign-jwt-hs256 verify-password verify-shared-secret
          calcit.web.http :refer $ CookieSpec SameSite bad-gateway bad-request clear-cookie-header created-json error-response etag-matches? forbidden format-etag-header header internal-error json-response not-found not-modified-response ok-json parse-strict-int query-first query-int read-body-text read-json-body set-cookie-header unauthorized with-error-request-id with-header
          calcit.web.router :refer $ CorsConfig Route WebContext bearer-or-cookie-auth-middleware cors-middleware cron-secret-middleware require-role-middleware route-param security-headers-middleware serve-http wrap-route wrap-routes
          unionid.protocol :refer $ PageSpec page-after page-forward
          wasi.app.config :refer $ AppConfig load-app-config
          wasi.app.db :refer $ db-admin-summary db-complete-task db-count-users db-create-task db-find-owner-task db-find-user-by-email db-health db-insert-user db-list-tasks-page db-next-user-id db-start-task db-sweep-expired unid-client unid-error->api-error
          wasi.app.domain :refer $ TaskRecord UserRecord UserRole admin-summary->json conflict-error expect-json-object json-opt-int json-opt-string json-req-string normalize-email parse-user-role principal->public-json role->roles-list task->json user->public-json
    'wasi.app.main $ %{} 'FileEntry
      :defs $ {}
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            fn-type $ Fn (-> Unit) (:features :io)
            let
                cfg-res $ build-app-config (Some |dev) None None None None None
                email-res $ normalize-email |Alice@Example.com
                st-json $ .to-json $ task-state->json (TaskState :running 1 |local)
              assert= true $ .ok? cfg-res
              assert= (Result :ok |alice@example.com) email-res
              assert= true $ .includes? st-json |Running
              println "|wasi-web-workflow domain self-check passed"
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            fn-type $ Fn $ -> Unit
            , &unit
          :schema $ quote $ Fn (-> Unit)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.main $ :require
          wasi.app.config :refer $ build-app-config
          wasi.app.domain :refer $ TaskState normalize-email task-state->json
          wasi.app.db :refer $ unid-error->api-error
          wasi.app.http :refer $ parse-optional-worker
