
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |wasi.app
  :entries $ {}
    :default $ {} (:description "|Pure domain & protocol self-check entry") (:init-fn 'wasi.app.main/main!) (:reload-fn 'wasi.app.main/reload!) (:target :native)
      :feature-policy $ {} $ :dynamic :error
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'wasi.app.web-types/WebOp
    :http $ {}
      :description "|WASI HTTP 0.2 incoming-handler entry for Spin and wasmtime serve"
      :init-fn 'wasi.app.http/handle-request
      :mode :native
      :reload-fn 'wasi.app.http/reload!
      :feature-policy $ {} $ :dynamic :error
      :modules $ []
    :web $ {}
      :description "|Browser Respo SPA entry (pure ESM, zero bundler)"
      :init-fn 'wasi.app.web/main!
      :reload-fn 'wasi.app.web/reload!
      :target :browser
      :feature-policy $ {} $ :dynamic :error
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'wasi.app.web-types/WebOp
  :files $ {}
    'wasi.app.assets $ %{} 'FileEntry
      :defs $ {}
        'StaticAsset $ %{} 'CodeEntry
          :code $ quote $ defstruct StaticAsset (:content-type String) (:cache-control String) (:body String)
          :schema $ quote StructDef
        'index-html-asset $ %{} 'CodeEntry
          :code $ quote $ defn index-html-asset ()
            fn-type $ Fn $ -> StaticAsset
            StaticAsset :content-type "|text/html; charset=utf-8" :cache-control |no-cache :body $ include-text |public/index.html
          :schema $ quote $ Fn (-> StaticAsset)
        'lookup-js-module-body $ %{} 'CodeEntry
          :code $ quote $ defn lookup-js-module-body (name)
            fn-type $ Fn String $ -> (Option String)
            cond
                = name |$runtime.mjs
                Some $ include-text |build/js-out/$runtime.mjs
              (= name |calcit.build-errors.mjs)
                Some $ include-text |build/js-out/calcit.build-errors.mjs
              (= name |calcit.core.mjs)
                Some $ include-text |build/js-out/calcit.core.mjs
              (= name |calcit.std.encoding.mjs)
                Some $ include-text |build/js-out/calcit.std.encoding.mjs
              (= name |calcit.std.pure.mjs)
                Some $ include-text |build/js-out/calcit.std.pure.mjs
              (= name |calcit.web.http.mjs)
                Some $ include-text |build/js-out/calcit.web.http.mjs
              (= name |index.mjs)
                Some $ include-text |build/js-out/index.mjs
              (= name |js-ffi.browser.mjs)
                Some $ include-text |build/js-out/js-ffi.browser.mjs
              (= name |js-ffi.contract.mjs)
                Some $ include-text |build/js-out/js-ffi.contract.mjs
              (= name |js-ffi.shared.mjs)
                Some $ include-text |build/js-out/js-ffi.shared.mjs
              (= name |main.mjs)
                Some $ include-text |build/js-out/main.mjs
              (= name |respo.controller.client.mjs)
                Some $ include-text |build/js-out/respo.controller.client.mjs
              (= name |respo.controller.resolve.mjs)
                Some $ include-text |build/js-out/respo.controller.resolve.mjs
              (= name |respo.core.mjs)
                Some $ include-text |build/js-out/respo.core.mjs
              (= name |respo.dom.mjs)
                Some $ include-text |build/js-out/respo.dom.mjs
              (= name |respo.ffi.browser.mjs)
                Some $ include-text |build/js-out/respo.ffi.browser.mjs
              (= name |respo.memo.mjs)
                Some $ include-text |build/js-out/respo.memo.mjs
              (= name |respo.render.diff.mjs)
                Some $ include-text |build/js-out/respo.render.diff.mjs
              (= name |respo.render.dom.mjs)
                Some $ include-text |build/js-out/respo.render.dom.mjs
              (= name |respo.render.effect.mjs)
                Some $ include-text |build/js-out/respo.render.effect.mjs
              (= name |respo.render.events.mjs)
                Some $ include-text |build/js-out/respo.render.events.mjs
              (= name |respo.render.patch.mjs)
                Some $ include-text |build/js-out/respo.render.patch.mjs
              (= name |respo.schema.mjs)
                Some $ include-text |build/js-out/respo.schema.mjs
              (= name |respo.util.detect.mjs)
                Some $ include-text |build/js-out/respo.util.detect.mjs
              (= name |respo.util.dom.mjs)
                Some $ include-text |build/js-out/respo.util.dom.mjs
              (= name |respo.util.format.mjs)
                Some $ include-text |build/js-out/respo.util.format.mjs
              (= name |respo.util.list.mjs)
                Some $ include-text |build/js-out/respo.util.list.mjs
              (= name |unionid.protocol.mjs)
                Some $ include-text |build/js-out/unionid.protocol.mjs
              (= name |unionid.wire.mjs)
                Some $ include-text |build/js-out/unionid.wire.mjs
              (= name |wasi.app.domain.mjs)
                Some $ include-text |build/js-out/wasi.app.domain.mjs
              (= name |wasi.app.web-api.mjs)
                Some $ include-text |build/js-out/wasi.app.web-api.mjs
              (= name |wasi.app.web-types.mjs)
                Some $ include-text |build/js-out/wasi.app.web-types.mjs
              (= name |wasi.app.web-ui.mjs)
                Some $ include-text |build/js-out/wasi.app.web-ui.mjs
              (= name |wasi.app.web.mjs)
                Some $ include-text |build/js-out/wasi.app.web.mjs
              true None
          :schema $ quote $ Fn String
            -> $ Option String
        'lookup-static-js-asset $ %{} 'CodeEntry
          :code $ quote $ defn lookup-static-js-asset (filepath)
            fn-type $ Fn String $ -> (Option StaticAsset)
            if
              or (.empty? filepath)
                or (.includes? filepath |..) (.includes? filepath |/)
              , None $ match (lookup-js-module-body filepath)
                (:none) None
                (:some body)
                  Some $ StaticAsset :content-type "|text/javascript; charset=utf-8" :cache-control "|public, max-age=0, must-revalidate" :body body
          :schema $ quote $ Fn String
            -> $ Option StaticAsset
          :tests $ [] $ %{} 'TestEntry (:name |asset-lookup-and-path-guard)
            :code $ quote $ do
              assert= true $ .some? $ wasi.app.assets/lookup-static-js-asset |wasi.app.web.mjs
              assert= true $ .some? $ wasi.app.assets/lookup-static-js-asset |$runtime.mjs
              assert= true $ .none? $ wasi.app.assets/lookup-static-js-asset |../secret.txt
              assert= true $ .none? $ wasi.app.assets/lookup-static-js-asset |nonexistent.mjs
            :tags $ #{} :pure
        'registered-js-modules $ %{} 'CodeEntry
          :code $ quote $ def registered-js-modules
            [] |$runtime.mjs |calcit.build-errors.mjs |calcit.core.mjs |calcit.std.encoding.mjs |calcit.std.pure.mjs |calcit.web.http.mjs |index.mjs |js-ffi.browser.mjs |js-ffi.contract.mjs |js-ffi.shared.mjs |main.mjs |respo.controller.client.mjs |respo.controller.resolve.mjs |respo.core.mjs |respo.dom.mjs |respo.ffi.browser.mjs |respo.memo.mjs |respo.render.diff.mjs |respo.render.dom.mjs |respo.render.effect.mjs |respo.render.events.mjs |respo.render.patch.mjs |respo.schema.mjs |respo.util.detect.mjs |respo.util.dom.mjs |respo.util.format.mjs |respo.util.list.mjs |unionid.protocol.mjs |unionid.wire.mjs |wasi.app.domain.mjs |wasi.app.web-api.mjs |wasi.app.web-types.mjs |wasi.app.web-ui.mjs |wasi.app.web.mjs
          :schema $ quote $ List String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.assets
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
        'AuthUser $ %{} 'CodeEntry
          :code $ quote $ defstruct AuthUser (:id Number) (:email String) (:role String) (:created-at-ms Number)
          :schema $ quote StructDef
        'CronRunRecord $ %{} 'CodeEntry
          :code $ quote $ defstruct CronRunRecord (:run-key String) (:swept-count Number) (:ran-at-ms Number)
          :schema $ quote StructDef
        'HealthInfo $ %{} 'CodeEntry
          :code $ quote $ defstruct HealthInfo (:ok Bool) (:service String) (:db-ok Bool) (:db-read-only Bool) (:timestamp-rfc3339 String)
          :schema $ quote StructDef
        'SweepResult $ %{} 'CodeEntry
          :code $ quote $ defstruct SweepResult (:run-key String) (:swept Number) (:replayed Bool)
          :schema $ quote StructDef
        'TaskCreateResult $ %{} 'CodeEntry
          :code $ quote $ defstruct TaskCreateResult (:task TaskRecord) (:replayed Bool)
          :schema $ quote StructDef
        'TaskListPage $ %{} 'CodeEntry
          :code $ quote $ defstruct TaskListPage
            :items $ List TaskRecord
            :next-cursor $ Option String
            :has-more Bool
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
        'auth-user-admin? $ %{} 'CodeEntry
          :code $ quote $ defn auth-user-admin? (user)
            fn-type $ Fn AuthUser $ -> Bool
            = (:role user) |admin
          :schema $ quote $ Fn AuthUser (-> Bool)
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
        'decode-json-tasks-loop $ %{} 'CodeEntry
          :code $ quote $ defn decode-json-tasks-loop (xs idx total acc)
            fn-type $ Fn (List JsonValue) Number Number (List TaskRecord)
              -> $ Result (List TaskRecord) String
            if (>= idx total) (Result :ok acc)
              match (.get xs idx)
                (:none) (Result :err "|unexpected missing array element")
                (:some item-jv)
                  match (json->task item-jv)
                    (:err msg) (Result :err msg)
                    (:ok item)
                      recur xs (+ idx 1) total $ .append acc item
          :schema $ quote $ Fn (List JsonValue) Number Number (List TaskRecord)
            -> $ Result (List TaskRecord) String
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
        'extract-api-error-message $ %{} 'CodeEntry
          :code $ quote $ defn extract-api-error-message (raw-body status)
            fn-type $ Fn String Number $ -> String
            let
                fallback $ str "|HTTP " status
              match (json:parse raw-body)
                (:err _) fallback
                (:ok doc)
                  match (expect-json-object doc)
                    (:err _) fallback
                    (:ok obj)
                      match (.get obj |error)
                        (:some err-jv)
                          match (expect-json-object err-jv)
                            (:err _) fallback
                            (:ok err-obj)
                              match (json-opt-string err-obj |message)
                                (:ok msg-opt) (.unwrap-or msg-opt fallback)
                                (:err _) fallback
                        (:none)
                          match (json-opt-string obj |message)
                            (:ok msg-opt) (.unwrap-or msg-opt fallback)
                            (:err _) fallback
          :schema $ quote $ Fn String Number (-> String)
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
        'json->admin-summary $ %{} 'CodeEntry
          :code $ quote $ defn json->admin-summary (doc)
            fn-type $ Fn JsonValue $ -> (Result AdminSummary String)
            match (expect-json-object doc)
              (:err msg) (Result :err msg)
              (:ok obj)
                match (json-req-int obj |users_total)
                  (:err msg) (Result :err msg)
                  (:ok users-total)
                    match (json-req-object obj |tasks_by_state)
                      (:err msg) (Result :err msg)
                      (:ok by-st)
                        match (json-req-int by-st |Pending)
                          (:err msg) (Result :err msg)
                          (:ok pending-n)
                            match (json-req-int by-st |Running)
                              (:err msg) (Result :err msg)
                              (:ok running-n)
                                match (json-req-int by-st |Done)
                                  (:err msg) (Result :err msg)
                                  (:ok done-n)
                                    match (json-req-int by-st |Expired)
                                      (:err msg) (Result :err msg)
                                      (:ok expired-n)
                                        match (json-req-object obj |cron_runs)
                                          (:err msg) (Result :err msg)
                                          (:ok cron-obj)
                                            match (json-req-int cron-obj |total_runs)
                                              (:err msg) (Result :err msg)
                                              (:ok cron-runs)
                                                match (json-req-int cron-obj |total_swept)
                                                  (:err msg) (Result :err msg)
                                                  (:ok cron-swept)
                                                    Result :ok $ AdminSummary :users-total users-total :tasks-pending pending-n :tasks-running running-n :tasks-done done-n :tasks-expired expired-n :cron-runs-total cron-runs :cron-swept-total cron-swept
          :schema $ quote $ Fn JsonValue
            -> $ Result AdminSummary String
          :tests $ [] $ %{} 'TestEntry (:name |summary-json-roundtrip)
            :code $ quote $ let
                s $ wasi.app.domain/AdminSummary :users-total 2 :tasks-pending 1 :tasks-running 0 :tasks-done 1 :tasks-expired 1 :cron-runs-total 1 :cron-swept-total 1
              assert= (Result :ok s)
                wasi.app.domain/json->admin-summary $ wasi.app.domain/admin-summary->json s
            :tags $ #{} :pure
        'json->auth-user $ %{} 'CodeEntry
          :code $ quote $ defn json->auth-user (doc)
            fn-type $ Fn JsonValue $ -> (Result AuthUser String)
            match (expect-json-object doc)
              (:err msg) (Result :err msg)
              (:ok outer)
                let
                    obj-res $ match (.get outer |user)
                      (:some nested) (expect-json-object nested)
                      (:none) (Result :ok outer)
                  match obj-res
                    (:err msg) (Result :err msg)
                    (:ok obj)
                      match (json-req-int obj |id)
                        (:err msg) (Result :err msg)
                        (:ok uid)
                          match (json-req-string obj |email)
                            (:err msg) (Result :err msg)
                            (:ok email)
                              match (json-req-string obj |role)
                                (:err msg) (Result :err msg)
                                (:ok role-str)
                                  match (parse-user-role role-str)
                                    (:err msg) (Result :err msg)
                                    (:ok parsed-role)
                                      match (json-req-int obj |created_at_ms)
                                        (:err msg) (Result :err msg)
                                        (:ok created-ms)
                                          Result :ok $ AuthUser :id uid :email email :role (role->string parsed-role) :created-at-ms created-ms
          :schema $ quote $ Fn JsonValue
            -> $ Result AuthUser String
          :tests $ [] $ %{} 'TestEntry (:name |user-json-roundtrip)
            :code $ quote $ let
                rec $ wasi.app.domain/UserRecord :id 3 :email |admin@example.com :password-hash |secret-phc :role (wasi.app.domain/UserRole :admin) :created-at-ms 12345
                env $ JsonValue :object $ {}
                  |ok $ JsonValue :bool true
                  |user $ wasi.app.domain/user->public-json rec
              assert=
                Result :ok $ wasi.app.domain/AuthUser :id 3 :email |admin@example.com :role |admin :created-at-ms 12345
                wasi.app.domain/json->auth-user env
            :tags $ #{} :pure
        'json->health-info $ %{} 'CodeEntry
          :code $ quote $ defn json->health-info (doc)
            fn-type $ Fn JsonValue $ -> (Result HealthInfo String)
            match (expect-json-object doc)
              (:err msg) (Result :err msg)
              (:ok obj)
                match (json-req-bool obj |ok)
                  (:err msg) (Result :err msg)
                  (:ok ok?)
                    match (json-req-string obj |service)
                      (:err msg) (Result :err msg)
                      (:ok svc)
                        match (json-req-object obj |db)
                          (:err msg) (Result :err msg)
                          (:ok db-obj)
                            match (json-req-bool db-obj |ok)
                              (:err msg) (Result :err msg)
                              (:ok db-ok)
                                match (json-req-bool db-obj |read_only)
                                  (:err msg) (Result :err msg)
                                  (:ok db-ro)
                                    match (json-req-string obj |timestamp_rfc3339)
                                      (:err msg) (Result :err msg)
                                      (:ok ts)
                                        Result :ok $ HealthInfo :ok ok? :service svc :db-ok db-ok :db-read-only db-ro :timestamp-rfc3339 ts
          :schema $ quote $ Fn JsonValue
            -> $ Result HealthInfo String
          :tests $ [] $ %{} 'TestEntry (:name |health-json-decode)
            :code $ quote $ match
              json:parse "|{\"ok\":true,\"service\":\"wasi-web-workflow\",\"db\":{\"ok\":true,\"read_only\":false},\"timestamp_rfc3339\":\"2026-12-26T12:00:00Z\"}"
              (:err msg) (raise msg)
              (:ok doc)
                assert=
                  Result :ok $ wasi.app.domain/HealthInfo :ok true :service |wasi-web-workflow :db-ok true :db-read-only false :timestamp-rfc3339 |2026-12-26T12:00:00Z
                  wasi.app.domain/json->health-info doc
            :tags $ #{} :pure
        'json->task $ %{} 'CodeEntry
          :code $ quote $ defn json->task (doc)
            fn-type $ Fn JsonValue $ -> (Result TaskRecord String)
            match (expect-json-object doc)
              (:err msg) (Result :err msg)
              (:ok outer)
                let
                    obj-res $ match (.get outer |task)
                      (:some nested) (expect-json-object nested)
                      (:none) (Result :ok outer)
                  match obj-res
                    (:err msg) (Result :err msg)
                    (:ok obj)
                      match (json-req-int obj |id)
                        (:err msg) (Result :err msg)
                        (:ok task-id)
                          match (json-req-string obj |owner_email)
                            (:err msg) (Result :err msg)
                            (:ok owner-email)
                              match (json-req-string obj |title)
                                (:err msg) (Result :err msg)
                                (:ok title)
                                  match (.get obj |state)
                                    (:none) (Result :err "|missing required field 'state'")
                                    (:some st-jv)
                                      match (json->task-state st-jv)
                                        (:err msg) (Result :err msg)
                                        (:ok st)
                                          match (json-opt-int obj |due_at_ms)
                                            (:err msg) (Result :err msg)
                                            (:ok due-opt)
                                              match (json-req-int obj |created_at_ms)
                                                (:err msg) (Result :err msg)
                                                (:ok created-ms)
                                                  Result :ok $ TaskRecord :id task-id :owner-email owner-email :title title :state st :due-at-ms due-opt :created-at-ms created-ms
          :schema $ quote $ Fn JsonValue
            -> $ Result TaskRecord String
          :tests $ [] $ %{} 'TestEntry (:name |task-json-roundtrip)
            :code $ quote $ let
                t $ wasi.app.domain/TaskRecord :id 7 :owner-email |alice@example.com :title "|Deploy WASI" :state (wasi.app.domain/TaskState :running 1 |respo) :due-at-ms (Some 9000) :created-at-ms 5000
              assert= (Result :ok t)
                wasi.app.domain/json->task $ wasi.app.domain/task->json t
            :tags $ #{} :pure
        'json->task-list-page $ %{} 'CodeEntry
          :code $ quote $ defn json->task-list-page (doc)
            fn-type $ Fn JsonValue $ -> (Result TaskListPage String)
            match (expect-json-object doc)
              (:err msg) (Result :err msg)
              (:ok obj)
                match (json-req-array obj |items)
                  (:err msg) (Result :err msg)
                  (:ok raw-items)
                    match
                      decode-json-tasks-loop raw-items 0 (.len raw-items) ([])
                      (:err msg) (Result :err msg)
                      (:ok items)
                        match (json-opt-string obj |next_cursor)
                          (:err msg) (Result :err msg)
                          (:ok next-cur)
                            match (json-req-bool obj |has_more)
                              (:err msg) (Result :err msg)
                              (:ok has-more)
                                Result :ok $ TaskListPage :items items :next-cursor next-cur :has-more has-more
          :schema $ quote $ Fn JsonValue
            -> $ Result TaskListPage String
          :tests $ [] $ %{} 'TestEntry (:name |page-json-decode)
            :code $ quote $ let
                t $ wasi.app.domain/TaskRecord :id 1 :owner-email |alice@example.com :title |First :state (wasi.app.domain/TaskState :pending) :due-at-ms None :created-at-ms 100
                payload $ JsonValue :object $ {}
                  |ok $ JsonValue :bool true
                  |items $ JsonValue :array $ [] (wasi.app.domain/task->json t)
                  |next_cursor $ JsonValue :string |cur-1
                  |has_more $ JsonValue :bool true
              assert=
                Result :ok $ wasi.app.domain/TaskListPage :items ([] t) :next-cursor (Some |cur-1) :has-more true
                wasi.app.domain/json->task-list-page payload
            :tags $ #{} :pure
        'json->task-state $ %{} 'CodeEntry
          :code $ quote $ defn json->task-state (doc)
            fn-type $ Fn JsonValue $ -> (Result TaskState String)
            match (expect-json-object doc)
              (:err msg) (Result :err msg)
              (:ok obj)
                match (json-req-string obj |tag)
                  (:err msg) (Result :err msg)
                  (:ok tag)
                    cond
                        = tag |Pending
                        Result :ok $ TaskState :pending
                      (= tag |Running)
                        match (json-req-int obj |attempt)
                          (:err msg) (Result :err msg)
                          (:ok attempt)
                            match (json-req-string obj |worker)
                              (:err msg) (Result :err msg)
                              (:ok worker)
                                Result :ok $ TaskState :running attempt worker
                      (= tag |Done)
                        match (json-req-int obj |completed_at_ms)
                          (:err msg) (Result :err msg)
                          (:ok completed-ms)
                            Result :ok $ TaskState :done completed-ms
                      (= tag |Expired)
                        match (json-req-int obj |expired_at_ms)
                          (:err msg) (Result :err msg)
                          (:ok expired-ms)
                            Result :ok $ TaskState :expired expired-ms
                      true $ Result :err $ str "|unknown TaskState tag '" tag |'
          :schema $ quote $ Fn JsonValue
            -> $ Result TaskState String
          :tests $ [] $ %{} 'TestEntry (:name |isomorphic-adt-json-roundtrip)
            :code $ quote $ let
                s1 $ wasi.app.domain/TaskState :pending
                s2 $ wasi.app.domain/TaskState :running 3 |wasi-worker
                s3 $ wasi.app.domain/TaskState :done 1700000000000
                s4 $ wasi.app.domain/TaskState :expired 1700000005000
              assert= (Result :ok s1)
                wasi.app.domain/json->task-state $ wasi.app.domain/task-state->json s1
              assert= (Result :ok s2)
                wasi.app.domain/json->task-state $ wasi.app.domain/task-state->json s2
              assert= (Result :ok s3)
                wasi.app.domain/json->task-state $ wasi.app.domain/task-state->json s3
              assert= (Result :ok s4)
                wasi.app.domain/json->task-state $ wasi.app.domain/task-state->json s4
            :tags $ #{} :pure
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
        'json-req-array $ %{} 'CodeEntry
          :code $ quote $ defn json-req-array (obj key)
            fn-type $ Fn (Map String JsonValue) String $ ->
              Result (List JsonValue) String
            match (.get obj key)
              (:none)
                Result :err $ str "|missing required array field '" key |'
              (:some v)
                match v
                  (:array items) (Result :ok items)
                  _ $ Result :err $ str "|field '" key "|' must be an array"
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result (List JsonValue) String
        'json-req-bool $ %{} 'CodeEntry
          :code $ quote $ defn json-req-bool (obj key)
            fn-type $ Fn (Map String JsonValue) String $ -> (Result Bool String)
            match (.get obj key)
              (:none)
                Result :err $ str "|missing required boolean field '" key |'
              (:some v)
                match v
                  (:bool b) (Result :ok b)
                  _ $ Result :err $ str "|field '" key "|' must be a boolean"
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result Bool String
        'json-req-int $ %{} 'CodeEntry
          :code $ quote $ defn json-req-int (obj key)
            fn-type $ Fn (Map String JsonValue) String $ -> (Result Number String)
            match (json-opt-int obj key)
              (:err msg) (Result :err msg)
              (:ok opt)
                match opt
                  (:none)
                    Result :err $ str "|missing required integer field '" key |'
                  (:some n) (Result :ok n)
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result Number String
        'json-req-object $ %{} 'CodeEntry
          :code $ quote $ defn json-req-object (obj key)
            fn-type $ Fn (Map String JsonValue) String $ ->
              Result (Map String JsonValue) String
            match (.get obj key)
              (:none)
                Result :err $ str "|missing required object field '" key |'
              (:some v)
                match v
                  (:object inner) (Result :ok inner)
                  _ $ Result :err $ str "|field '" key "|' must be an object"
          :schema $ quote $ Fn (Map String JsonValue) String
            -> $ Result (Map String JsonValue) String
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
        'task-state-label $ %{} 'CodeEntry
          :code $ quote $ defn task-state-label (st)
            fn-type $ Fn TaskState $ -> String
            match st
              (:pending) |Pending
              (:running attempt worker) (str "|Running (attempt " attempt "| · " worker "|)")
              (:done _completed-ms) |Done
              (:expired _expired-ms) "|Expired (swept by Cron)"
          :schema $ quote $ Fn TaskState (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |adt-labels)
            :code $ quote $ do
              assert= |Pending $ wasi.app.domain/task-state-label $ wasi.app.domain/TaskState :pending
              assert= "|Running (attempt 2 · spin-worker)" $ wasi.app.domain/task-state-label $ wasi.app.domain/TaskState :running 2 |spin-worker
              assert= |Done $ wasi.app.domain/task-state-label $ wasi.app.domain/TaskState :done 100
              assert= "|Expired (swept by Cron)" $ wasi.app.domain/task-state-label $ wasi.app.domain/TaskState :expired 200
            :tags $ #{} :pure
        'task-state-tag $ %{} 'CodeEntry
          :code $ quote $ defn task-state-tag (st)
            fn-type $ Fn TaskState $ -> String
            match st
              (:pending) |Pending
              (:running _attempt _worker) |Running
              (:done _completed-ms) |Done
              (:expired _expired-ms) |Expired
          :schema $ quote $ Fn TaskState (-> String)
        'user->public-json $ %{} 'CodeEntry
          :code $ quote $ defn user->public-json (user)
            fn-type $ Fn UserRecord $ -> JsonValue
            JsonValue :object $ {}
              |id $ JsonValue :number $ :id user
              |email $ JsonValue :string $ :email user
              |role $ JsonValue :string $ role->string (:role user)
              |created_at_ms $ JsonValue :number $ :created-at-ms user
          :schema $ quote $ Fn UserRecord (-> JsonValue)
        'validate-task-title $ %{} 'CodeEntry
          :code $ quote $ defn validate-task-title (raw-title)
            fn-type $ Fn String $ -> (Result String String)
            let
                title $ .trim raw-title "| "
                n $ .len title
              if
                or (= n 0) (> n 200)
                Result :err "|title must be between 1 and 200 characters"
                Result :ok title
          :schema $ quote $ Fn String
            -> $ Result String String
          :tests $ [] $ %{} 'TestEntry (:name |title-trim-and-bounds)
            :code $ quote $ do
              assert= (Result :ok "|Rotate token") (wasi.app.domain/validate-task-title "|  Rotate token  ")
              assert= true $ .err? $ wasi.app.domain/validate-task-title "|   "
            :tags $ #{} :pure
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
                  Route :method (HttpMethod :get) :pattern |/ :handler $ make-index-html-handler
                  Route :method (HttpMethod :get) :pattern |/index.html :handler $ make-index-html-handler
                  Route :method (HttpMethod :get) :pattern |/assets/*filepath :handler $ make-static-asset-handler
                  Route :method (HttpMethod :get) :pattern |/health :handler $ make-health-handler cfg
                  Route :method (HttpMethod :post) :pattern |/api/auth/register :handler $ make-register-handler cfg
                  Route :method (HttpMethod :post) :pattern |/api/auth/login :handler $ make-login-handler cfg
                  Route :method (HttpMethod :post) :pattern |/api/auth/logout :handler $ make-logout-handler cfg
                authed-routes $ wrap-routes ([] auth-mw)
                  []
                    Route :method (HttpMethod :get) :pattern |/api/auth/me :handler $ make-me-handler cfg
                    Route :method (HttpMethod :get) :pattern |/api/events/stream :handler $ make-events-stream-handler cfg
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
        'build-sse-connected-event $ %{} 'CodeEntry
          :code $ quote $ defn build-sse-connected-event (event-id req-id principal)
            fn-type $ Fn String String AuthPrincipal $ -> SseEvent
            let
                roles-jv $ .map (:roles principal)
                  fn (r)
                    fn-type $ Fn String $ -> JsonValue
                    JsonValue :string r
                primary-role $ .unwrap-or
                  .get (:roles principal) 0
                  , |user
                payload $ JsonValue :object $ {}
                  |ok $ JsonValue :bool true
                  |request_id $ JsonValue :string req-id
                  |subject $ JsonValue :string $ :subject principal
                  |role $ JsonValue :string primary-role
                  |roles $ JsonValue :array roles-jv
              sse-event (Some |connected) (Some event-id)
                Some $ assert-type 5000 UInt32
                .to-json payload
          :schema $ quote $ Fn String String AuthPrincipal (-> SseEvent)
        'build-sse-tasks-snapshot-event $ %{} 'CodeEntry
          :code $ quote $ defn build-sse-tasks-snapshot-event (event-id req-id subject page-res)
            fn-type $ Fn String String String TaskPageResult $ -> SseEvent
            let
                items-jv $ .map (:items page-res)
                  fn (t) (task->json t)
                pg $ :page page-res
                next-cur-jv $ match (:next-cursor pg)
                  (:none) (JsonValue :null)
                  (:some cur) (JsonValue :string cur)
                payload $ JsonValue :object $ {}
                  |ok $ JsonValue :bool true
                  |request_id $ JsonValue :string req-id
                  |subject $ JsonValue :string subject
                  |items $ JsonValue :array items-jv
                  |next_cursor next-cur-jv
                  |has_more $ JsonValue :bool $ :has-more pg
              sse-event (Some |tasks-snapshot) (Some event-id) None $ .to-json payload
          :schema $ quote $ Fn String String String TaskPageResult (-> SseEvent)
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
        'make-events-stream-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-events-stream-handler (cfg)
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
                      let
                          req-id $ :request-id ctx
                          extra-headers $ [] (make-header |X-Request-Id req-id) (make-header |X-Content-Type-Options |nosniff) (make-header |X-Frame-Options |DENY)
                          stream-res $ sse-stream-response! extra-headers $ fn (writer)
                            fn-type $ Fn HttpStreamWriter
                              -> $ Result Unit String
                              :features :io
                            let
                                connected-ev $ build-sse-connected-event (uuid-v7!) req-id principal
                              match (sse-write-event! writer connected-ev)
                                (:err err) (Result :err err)
                                (:ok _)
                                  match
                                    db-list-tasks-page (unid-client cfg) req-id (:subject principal) spec
                                    (:err err)
                                      let
                                          api-err $ unid-error->api-error err req-id
                                          err-payload $ JsonValue :object $ {}
                                            |ok $ JsonValue :bool false
                                            |request_id $ JsonValue :string req-id
                                            |code $ JsonValue :string $ :code api-err
                                            |message $ JsonValue :string $ :message api-err
                                        sse-write-event! writer $ sse-named |error $ .to-json err-payload
                                    (:ok page-res)
                                      let
                                          snapshot-ev $ build-sse-tasks-snapshot-event (uuid-v7!) req-id (:subject principal) page-res
                                        sse-write-event! writer snapshot-ev
                        match stream-res
                          (:ok resp) resp
                          (:err msg) (ctx-internal-error ctx msg)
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
        'make-index-html-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-index-html-handler ()
            fn-type $ Fn $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              serve-static-asset ctx $ index-html-asset
          :schema $ quote $ Fn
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
        'make-static-asset-handler $ %{} 'CodeEntry
          :code $ quote $ defn make-static-asset-handler ()
            fn-type $ Fn $ ->
              Fn WebContext (-> HttpResponse) (:features :io)
            fn (ctx)
              fn-type $ Fn WebContext (-> HttpResponse) (:features :io)
              match (route-param ctx |filepath)
                (:none) (ctx-not-found ctx "|missing asset path")
                (:some filepath)
                  match (lookup-static-js-asset filepath)
                    (:none)
                      ctx-not-found ctx $ str "|static asset not found: " filepath
                    (:some asset) (serve-static-asset ctx asset)
          :schema $ quote $ Fn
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
        'serve-static-asset $ %{} 'CodeEntry
          :code $ quote $ defn serve-static-asset (ctx asset)
            fn-type $ Fn WebContext StaticAsset $ -> HttpResponse
            let
                etag-tok $ sha256 $ :body asset
              if
                etag-matches? (:request ctx) etag-tok
                not-modified-response etag-tok
                ->
                  text-response (assert-type 200 UInt16) (:body asset)
                  with-header |Content-Type $ :content-type asset
                  with-header |Cache-Control $ :cache-control asset
                  with-header |ETag $ format-etag-header etag-tok
          :schema $ quote $ Fn WebContext StaticAsset (-> HttpResponse)
        'session-cookie-spec $ %{} 'CodeEntry
          :code $ quote $ defn session-cookie-spec (cfg)
            fn-type $ Fn AppConfig $ -> CookieSpec
            CookieSpec :path |/ :max-age (Some 604800) :http-only true :secure
              not $ :dev-mode cfg
              , :same-site $ SameSite :lax
          :schema $ quote $ Fn AppConfig (-> CookieSpec)
        'stream-sse-snapshot-frames! $ %{} 'CodeEntry
          :code $ quote $ defn stream-sse-snapshot-frames! (extra-headers connected-ev snapshot-ev)
            fn-type $ Fn (List HttpHeader) SseEvent SseEvent $ -> (Result HttpResponse String)
            sse-stream-response! extra-headers $ fn (writer)
              fn-type $ Fn HttpStreamWriter $ -> (Result Unit String)
              match (sse-write-event! writer connected-ev)
                (:err err) (Result :err err)
                (:ok _) (sse-write-event! writer snapshot-ev)
          :schema $ quote $ Fn (List HttpHeader) SseEvent SseEvent
            -> $ Result HttpResponse String
          :tests $ [] $ %{} 'TestEntry (:name |connected-and-tasks-snapshot-frames)
            :code $ quote $ let
                principal $ calcit.web.auth/AuthPrincipal :subject |alice@example.com :roles ([] |user) :issued-at-ms 1000 :expires-at-ms 9000 :session-id |sid-1
                task1 $ wasi.app.domain/TaskRecord :id 1 :owner-email |alice@example.com :title "|Stream snapshot" :state (wasi.app.domain/TaskState :pending) :due-at-ms None :created-at-ms 1000
                pg $ unionid.protocol/PageInfo :limit 20 :direction (unionid.protocol/PageDirection :forward) :snapshot-sequence |1 :next-cursor None :previous-cursor None :has-more false
                page-res $ wasi.app.domain/TaskPageResult :items ([] task1) :page pg
                ev1 $ wasi.app.http/build-sse-connected-event |01900000-0000-7000-8000-000000000001 |req-sse-1 principal
                ev2 $ wasi.app.http/build-sse-tasks-snapshot-event |01900000-0000-7000-8000-000000000002 |req-sse-1 |alice@example.com page-res
                res $ wasi.app.http/stream-sse-snapshot-frames!
                  [] $ calcit.web.http/make-header |X-Request-Id |req-sse-1
                  , ev1 ev2
              match res
                (:err err) (raise err)
                (:ok resp)
                  do
                    assert= 200 $ :status resp
                    match (:body resp)
                      (:text body-str)
                        do
                          assert= true $ .includes? body-str "|event: connected\nid: 01900000-0000-7000-8000-000000000001\nretry: 5000\ndata: "
                          assert= true $ .includes? body-str "|event: tasks-snapshot\nid: 01900000-0000-7000-8000-000000000002\ndata: "
                      (:empty) (raise "|expected :text SSE body")
                      (:bytes _) (raise "|expected :text SSE body")
              match
                json:parse $ :data ev2
                (:err err) (raise err)
                (:ok doc)
                  assert=
                    Result :ok $ wasi.app.domain/TaskListPage :items ([] task1) :next-cursor None :has-more false
                    wasi.app.domain/json->task-list-page doc
            :tags $ #{} :pure
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.http $ :require
          calcit.std.date.wit :refer $ to-rfc3339-utc
          calcit.std.hash.wit :refer $ sha256
          calcit.web.auth :refer $ AuthPrincipal hash-password seal-session sign-jwt-hs256 verify-password verify-shared-secret
          calcit.web.http :refer $ CookieSpec SameSite bad-gateway bad-request clear-cookie-header created-json error-response etag-matches? forbidden format-etag-header header internal-error json-response make-header not-found not-modified-response ok-json parse-strict-int query-first query-int read-body-text read-json-body set-cookie-header text-response unauthorized with-error-request-id with-header
          calcit.web.router :refer $ CorsConfig Route WebContext bearer-or-cookie-auth-middleware cors-middleware cron-secret-middleware require-role-middleware route-param security-headers-middleware serve-http wrap-route wrap-routes
          unionid.protocol :refer $ PageSpec page-after page-forward
          wasi.app.assets :refer $ StaticAsset index-html-asset lookup-static-js-asset
          wasi.app.config :refer $ AppConfig load-app-config
          wasi.app.db :refer $ db-admin-summary db-complete-task db-count-users db-create-task db-find-owner-task db-find-user-by-email db-health db-insert-user db-list-tasks-page db-next-user-id db-start-task db-sweep-expired unid-client unid-error->api-error
          wasi.app.domain :refer $ TaskPageResult TaskRecord UserRecord UserRole admin-summary->json conflict-error expect-json-object json-opt-int json-opt-string json-req-string normalize-email parse-user-role role->roles-list task->json user->public-json
          calcit.std.uuid :refer $ uuid-v7!
          calcit.web.sse :refer $ SseEvent sse-event sse-named sse-stream-response! sse-write-event!
    'wasi.app.main $ %{} 'FileEntry
      :defs $ {}
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            fn-type $ Fn (-> Unit) (:features :io)
            let
                cfg-res $ build-app-config (Some |dev) None None None None None
                email-res $ normalize-email |Alice@Example.com
                st-json $ .to-json $ task-state->json (TaskState :running 1 |local)
                ev-id $ uuid-v7!
              assert= true $ .ok? cfg-res
              assert= (Result :ok |alice@example.com) email-res
              assert= true $ .includes? st-json |Running
              assert= true $ valid-uuid? ev-id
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
          wasi.app.http :refer $ build-sse-connected-event build-sse-tasks-snapshot-event parse-optional-worker stream-sse-snapshot-frames!
          wasi.app.web-types :refer $ WebOp apply-draft-op initial-store
          calcit.std.uuid :refer $ uuid-v7! valid-uuid?
    'wasi.app.web $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry
          :code $ quote $ defref *store initial-store
          :schema $ quote $ Ref AppStore
        'bootstrap-session! $ %{} 'CodeEntry
          :code $ quote $ defn bootstrap-session! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            load-health!
            fetch-me! $ fn (res)
              fn-type $ Fn
                Result (Option AuthUser) String
                -> Unit
                :features :io :js-ffi :state
              match res
                (:err msg)
                  do
                    reset! *store $ -> @*store (assoc :auth-checked true)
                      assoc :error-banner $ Some msg
                    render-app!
                (:ok user-opt)
                  match user-opt
                    (:none)
                      do
                        reset! *store $ -> @*store (assoc :user None) (assoc :auth-checked true)
                        render-app!
                    (:some user) (on-authenticated! user None)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            fn-type $ Fn WebOp (-> Unit) (:features :io :js-ffi :state)
            match op
              (:submit-auth) (handle-submit-auth!)
              (:logout) (handle-logout!)
              (:create-task) (handle-create-task!)
              (:start-task task-id) (handle-start-task! task-id)
              (:complete-task task-id) (handle-complete-task! task-id)
              (:refresh-tasks)
                load-tasks-page! $ :current-cursor @*store
              (:first-page) (load-tasks-page! None)
              (:next-page)
                match (:next-cursor @*store)
                  (:none) &unit
                  (:some cur)
                    load-tasks-page! $ Some cur
              (:load-admin-summary) (load-admin-summary!)
              (:refresh-health) (load-health!)
              _ $ do
                reset! *store $ apply-draft-op @*store op
                render-app!
          :schema $ quote $ Fn WebOp (-> Unit) (:features :io :js-ffi :state)
        'handle-complete-task! $ %{} 'CodeEntry
          :code $ quote $ defn handle-complete-task! (task-id)
            fn-type $ Fn Number (-> Unit) (:features :io :js-ffi :state)
            reset! *store $ -> @*store (assoc :busy true) (assoc :error-banner None)
            render-app!
            complete-task! task-id $ fn (res)
              fn-type $ Fn (Result wasi.app.domain/TaskRecord String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg) (set-error! msg)
                (:ok updated)
                  do
                    reset! *store $ upsert-store-task @*store updated
                    render-app!
                    match (:user @*store)
                      (:none) &unit
                      (:some u)
                        if (auth-user-admin? u) (load-admin-summary!) &unit
          :schema $ quote $ Fn Number (-> Unit) (:features :io :js-ffi :state)
        'handle-create-task! $ %{} 'CodeEntry
          :code $ quote $ defn handle-create-task! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            let
                st @*store
              match
                validate-task-title $ :task-title-draft st
                (:err msg) (set-error! msg)
                (:ok clean-title)
                  do
                    reset! *store $ -> st (assoc :busy true) (assoc :error-banner None) (assoc :notice-banner None)
                    render-app!
                    create-task! clean-title (:create-overdue st)
                      fn (res)
                        fn-type $ Fn (Result wasi.app.domain/TaskRecord String) (-> Unit) (:features :io :js-ffi :state)
                        match res
                          (:err msg) (set-error! msg)
                          (:ok created)
                            do
                              reset! *store $ -> @*store (assoc :task-title-draft |) (assoc :create-overdue false)
                                assoc :notice-banner $ Some $ str "|Created task #" (:id created)
                              load-tasks-page! None
                              match (:user @*store)
                                (:none) &unit
                                (:some u)
                                  if (auth-user-admin? u) (load-admin-summary!) &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'handle-logout! $ %{} 'CodeEntry
          :code $ quote $ defn handle-logout! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            reset! *store $ -> @*store (assoc :busy true) (assoc :error-banner None)
            render-app!
            submit-logout! $ fn (res)
              fn-type $ Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg) (set-error! msg)
                (:ok _)
                  do
                    reset! *store $ -> initial-store
                      assoc :health $ :health @*store
                      assoc :auth-checked true
                      assoc :notice-banner $ Some "|Signed out cleanly."
                    render-app!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'handle-start-task! $ %{} 'CodeEntry
          :code $ quote $ defn handle-start-task! (task-id)
            fn-type $ Fn Number (-> Unit) (:features :io :js-ffi :state)
            reset! *store $ -> @*store (assoc :busy true) (assoc :error-banner None)
            render-app!
            start-task! task-id $ fn (res)
              fn-type $ Fn (Result wasi.app.domain/TaskRecord String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg) (set-error! msg)
                (:ok updated)
                  do
                    reset! *store $ upsert-store-task @*store updated
                    render-app!
                    match (:user @*store)
                      (:none) &unit
                      (:some u)
                        if (auth-user-admin? u) (load-admin-summary!) &unit
          :schema $ quote $ Fn Number (-> Unit) (:features :io :js-ffi :state)
        'handle-submit-auth! $ %{} 'CodeEntry
          :code $ quote $ defn handle-submit-auth! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            let
                st @*store
              match
                normalize-email $ :email-draft st
                (:err msg) (set-error! msg)
                (:ok clean-email)
                  if
                    <
                      .len $ :password-draft st
                      , 8
                    set-error! "|password must be at least 8 characters"
                    do
                      reset! *store $ -> st (assoc :busy true) (assoc :error-banner None) (assoc :notice-banner None)
                      render-app!
                      submit-auth! (:auth-mode st) clean-email (:password-draft st)
                        fn (res)
                          fn-type $ Fn (Result AuthUser String) (-> Unit) (:features :io :js-ffi :state)
                          match res
                            (:err msg) (set-error! msg)
                            (:ok user)
                              on-authenticated! user $ Some $ str "|Signed in as " (:email user)
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'load-admin-summary! $ %{} 'CodeEntry
          :code $ quote $ defn load-admin-summary! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            fetch-admin-summary! $ fn (res)
              fn-type $ Fn (Result wasi.app.domain/AdminSummary String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg) (set-error! msg)
                (:ok summary)
                  do
                    reset! *store $ -> @*store
                      assoc :admin-summary $ Some summary
                      assoc :busy false
                    render-app!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'load-health! $ %{} 'CodeEntry
          :code $ quote $ defn load-health! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            fetch-health! $ fn (res)
              fn-type $ Fn (Result wasi.app.domain/HealthInfo String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:ok h)
                  do
                    reset! *store $ -> @*store
                      assoc :health $ Some h
                      assoc :health-error None
                    render-app!
                (:err msg)
                  do
                    reset! *store $ -> @*store (assoc :health None)
                      assoc :health-error $ Some msg
                    render-app!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'load-tasks-page! $ %{} 'CodeEntry
          :code $ quote $ defn load-tasks-page! (cursor-opt)
            fn-type $ Fn (Option String) (-> Unit) (:features :io :js-ffi :state)
            reset! *store $ assoc @*store :busy true
            render-app!
            fetch-tasks! page-size cursor-opt $ fn (res)
              fn-type $ Fn (Result wasi.app.domain/TaskListPage String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg) (set-error! msg)
                (:ok page)
                  do
                    reset! *store $ apply-task-page @*store cursor-opt page
                    render-app!
          :schema $ quote $ Fn (Option String) (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            render-app!
            bootstrap-session!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            fn-type $ Fn (-> DomElement) (:features :js-ffi)
            match (query-selector |#app)
              (:some el) el
              (:none) (raise "|Missing #app mount target")
          :schema $ quote $ Fn (-> DomElement) (:features :js-ffi)
        'on-authenticated! $ %{} 'CodeEntry
          :code $ quote $ defn on-authenticated! (user notice-opt)
            fn-type $ Fn AuthUser (Option String) (-> Unit) (:features :io :js-ffi :state)
            reset! *store $ -> @*store
              assoc :user $ Some user
              assoc :auth-checked true
              assoc :password-draft |
              assoc :busy false
              assoc :error-banner None
              assoc :notice-banner notice-opt
            render-app!
            load-tasks-page! None
            if (auth-user-admin? user) (load-admin-summary!) &unit
          :schema $ quote $ Fn AuthUser (Option String) (-> Unit) (:features :io :js-ffi :state)
        'page-size $ %{} 'CodeEntry
          :code $ quote $ def page-size 5
          :schema $ quote Number
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            clear-cache!
            render-app!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            fn-type $ Fn (-> Unit) (:features :io :js-ffi :state)
            render-with! (mount-target)
              fn () $ comp-app @*store
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'set-error! $ %{} 'CodeEntry
          :code $ quote $ defn set-error! (msg)
            fn-type $ Fn String (-> Unit) (:features :io :js-ffi :state)
            reset! *store $ -> @*store (assoc :busy false)
              assoc :error-banner $ Some msg
            render-app!
          :schema $ quote $ Fn String (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.web $ :require
          respo.core :refer $ clear-cache! render-with!
          respo.dom :refer $ DomElement
          respo.ffi.browser :refer $ query-selector
          wasi.app.domain :refer $ AuthUser auth-user-admin? normalize-email validate-task-title
          wasi.app.web-api :refer $ complete-task! create-task! fetch-admin-summary! fetch-health! fetch-me! fetch-tasks! start-task! submit-auth! submit-logout!
          wasi.app.web-types :refer $ AppStore WebOp apply-draft-op apply-task-page initial-store upsert-store-task
          wasi.app.web-ui :refer $ comp-app
    'wasi.app.web-api $ %{} 'FileEntry
      :defs $ {}
        'ApiTextReply $ %{} 'CodeEntry
          :code $ quote $ defstruct ApiTextReply (:status Number) (:ok? Bool) (:body String)
          :schema $ quote StructDef
        'FetchInit $ %{} 'CodeEntry
          :code $ quote $ defstruct FetchInit (:method String) (:headers shared/HeadersHost) (:credentials String)
            :body $ Option String
          :schema $ quote StructDef
        'HeaderPair $ %{} 'CodeEntry
          :code $ quote $ defstruct HeaderPair (:name String) (:value String)
          :schema $ quote StructDef
        'WebPromiseHost $ %{} 'CodeEntry
          :code $ quote $ deftrait WebPromiseHost
            .then! $ Fn WebPromiseHost
              Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
              -> WebPromiseHost
            .catch! $ Fn WebPromiseHost
              Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
              -> WebPromiseHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:catch! |catch) (:then! |then)
          :schema $ quote Trait
        'apply-headers-loop! $ %{} 'CodeEntry
          :code $ quote $ defn apply-headers-loop! (hdrs pairs idx total)
            fn-type $ Fn shared/HeadersHost (List HeaderPair) Number Number (-> Unit) (:features :js-ffi)
            if (>= idx total) &unit $ match (.get pairs idx)
              (:none) &unit
              (:some pair)
                do
                  shared/headers-set! hdrs (:name pair) (:value pair)
                  recur hdrs pairs (+ idx 1) total
          :schema $ quote $ Fn shared/HeadersHost (List HeaderPair) Number Number (-> Unit) (:features :js-ffi)
        'build-tasks-url $ %{} 'CodeEntry
          :code $ quote $ defn build-tasks-url (limit cursor-opt)
            fn-type $ Fn Number (Option String) (-> String) (:features :js-ffi)
            let
                params $ shared/search-params-create |
                _ $ shared/search-params-set! params |limit $ str limit
                _ $ match cursor-opt
                  (:none) &unit
                  (:some cur) (shared/search-params-set! params |cursor cur)
              str |/api/tasks? $ shared/search-params-string params
          :schema $ quote $ Fn Number (Option String) (-> String) (:features :js-ffi)
        'complete-task! $ %{} 'CodeEntry
          :code $ quote $ defn complete-task! (task-id on-done!)
            fn-type $ Fn Number
              Fn (Result TaskRecord String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                url $ str |/api/tasks/ task-id |/complete
              fetch-same-origin! url (shared/HttpMethod :post) ([]) None $ fn (res)
                fn-type $ Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
                match res
                  (:err msg)
                    on-done! $ Result :err msg
                  (:ok reply)
                    match (parse-ok-doc reply)
                      (:err msg)
                        on-done! $ Result :err msg
                      (:ok doc)
                        on-done! $ json->task doc
          :schema $ quote $ Fn Number
            Fn (Result TaskRecord String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'create-task! $ %{} 'CodeEntry
          :code $ quote $ defn create-task! (title overdue? on-done!)
            fn-type $ Fn String Bool
              Fn (Result TaskRecord String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                due-jv $ if overdue?
                  JsonValue :number $ -
                    floor $ shared/now-ms
                    , 1000
                  JsonValue :null
                payload $ .to-json $ JsonValue :object
                  {}
                    |title $ JsonValue :string title
                    |due_at_ms due-jv
                hdrs $ [] (HeaderPair :name |Content-Type :value |application/json)
                  HeaderPair :name |Idempotency-Key :value $ str |web- $ shared/random-uuid
              fetch-same-origin! |/api/tasks (shared/HttpMethod :post) hdrs (Some payload)
                fn (res)
                  fn-type $ Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
                  match res
                    (:err msg)
                      on-done! $ Result :err msg
                    (:ok reply)
                      match (parse-ok-doc reply)
                        (:err msg)
                          on-done! $ Result :err msg
                        (:ok doc)
                          on-done! $ json->task doc
          :schema $ quote $ Fn String Bool
            Fn (Result TaskRecord String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'fetch-admin-summary! $ %{} 'CodeEntry
          :code $ quote $ defn fetch-admin-summary! (on-done!)
            fn-type $ Fn
              Fn (Result AdminSummary String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            fetch-same-origin! |/api/admin/summary (shared/HttpMethod :get) ([]) None $ fn (res)
              fn-type $ Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg)
                  on-done! $ Result :err msg
                (:ok reply)
                  match (parse-ok-doc reply)
                    (:err msg)
                      on-done! $ Result :err msg
                    (:ok doc)
                      on-done! $ json->admin-summary doc
          :schema $ quote $ Fn
            Fn (Result AdminSummary String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'fetch-health! $ %{} 'CodeEntry
          :code $ quote $ defn fetch-health! (on-done!)
            fn-type $ Fn
              Fn (Result HealthInfo String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            fetch-same-origin! |/health (shared/HttpMethod :get) ([]) None $ fn (res)
              fn-type $ Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg)
                  on-done! $ Result :err msg
                (:ok reply)
                  match (parse-ok-doc reply)
                    (:err msg)
                      on-done! $ Result :err msg
                    (:ok doc)
                      on-done! $ json->health-info doc
          :schema $ quote $ Fn
            Fn (Result HealthInfo String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'fetch-me! $ %{} 'CodeEntry
          :code $ quote $ defn fetch-me! (on-done!)
            fn-type $ Fn
              Fn
                Result (Option AuthUser) String
                -> Unit
                :features :io :js-ffi :state
              -> Unit
              :features :io :js-ffi :state
            fetch-same-origin! |/api/auth/me (shared/HttpMethod :get) ([]) None $ fn (res)
              fn-type $ Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg)
                  on-done! $ Result :err msg
                (:ok reply)
                  if
                    = (:status reply) 401
                    on-done! $ Result :ok None
                    match (parse-ok-doc reply)
                      (:err msg)
                        on-done! $ Result :err msg
                      (:ok doc)
                        match (json->auth-user doc)
                          (:err msg)
                            on-done! $ Result :err msg
                          (:ok user)
                            on-done! $ Result :ok $ Some user
          :schema $ quote $ Fn
            Fn
              Result (Option AuthUser) String
              -> Unit
              :features :io :js-ffi :state
            -> Unit
            :features :io :js-ffi :state
        'fetch-same-origin! $ %{} 'CodeEntry
          :code $ quote $ defn fetch-same-origin! (url method header-pairs body-opt on-done!)
            fn-type $ Fn String shared/HttpMethod (List HeaderPair) (Option String)
              Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                hdrs $ shared/headers-create
                _ $ apply-headers-loop! hdrs header-pairs 0 $ .len header-pairs
                init $ to-js-dict $ FetchInit :method (shared/http-method-label method) :headers hdrs :credentials |same-origin :body body-opt
                fail-cb! $ fn (raw-err)
                  fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                  on-done! $ Result :err $ :message (shared/normalize-error raw-err)
              observe-web-promise! (js/fetch url init)
                fn (raw-resp)
                  fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                  match
                    try-js $ shared/response-host $ contract/expect-object |fetch.response raw-resp
                    (:err msg)
                      on-done! $ Result :err msg
                    (:ok resp)
                      let
                          status $ resp :status
                          ok? $ resp :ok?
                        observe-web-promise! (resp .text)
                          fn (raw-text)
                            fn-type $ Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
                            match
                              try-js $ contract/expect-string |Response.text raw-text
                              (:err msg)
                                on-done! $ Result :err msg
                              (:ok body-text)
                                on-done! $ Result :ok $ ApiTextReply :status status :ok? ok? :body body-text
                          , fail-cb!
                , fail-cb!
          :schema $ quote $ Fn String shared/HttpMethod (List HeaderPair) (Option String)
            Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'fetch-tasks! $ %{} 'CodeEntry
          :code $ quote $ defn fetch-tasks! (limit cursor-opt on-done!)
            fn-type $ Fn Number (Option String)
              Fn (Result TaskListPage String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                url $ build-tasks-url limit cursor-opt
              fetch-same-origin! url (shared/HttpMethod :get) ([]) None $ fn (res)
                fn-type $ Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
                match res
                  (:err msg)
                    on-done! $ Result :err msg
                  (:ok reply)
                    match (parse-ok-doc reply)
                      (:err msg)
                        on-done! $ Result :err msg
                      (:ok doc)
                        on-done! $ json->task-list-page doc
          :schema $ quote $ Fn Number (Option String)
            Fn (Result TaskListPage String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'observe-web-promise! $ %{} 'CodeEntry
          :code $ quote $ defn observe-web-promise! (raw ready! failed!)
            fn-type $ Fn T
              Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
              Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :generics T
              :features :io :js-ffi :state
            let
                host $ js-cast (js/Promise.resolve raw) WebPromiseHost
                handled $ host .then! ready!
              handled .catch! failed!
              , &unit
          :schema $ quote $ Fn T
            Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
            Fn (JsNullish JsObject) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :generics T
            :features :io :js-ffi :state
        'parse-ok-doc $ %{} 'CodeEntry
          :code $ quote $ defn parse-ok-doc (reply)
            fn-type $ Fn ApiTextReply $ -> (Result JsonValue String)
            if (:ok? reply)
              json:parse $ :body reply
              Result :err $ extract-api-error-message (:body reply) (:status reply)
          :schema $ quote $ Fn ApiTextReply
            -> $ Result JsonValue String
        'start-task! $ %{} 'CodeEntry
          :code $ quote $ defn start-task! (task-id on-done!)
            fn-type $ Fn Number
              Fn (Result TaskRecord String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                url $ str |/api/tasks/ task-id |/start
                payload $ .to-json $ JsonValue :object
                  {} $ |worker $ JsonValue :string |respo-web
                hdrs $ [] $ HeaderPair :name |Content-Type :value |application/json
              fetch-same-origin! url (shared/HttpMethod :post) hdrs (Some payload)
                fn (res)
                  fn-type $ Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
                  match res
                    (:err msg)
                      on-done! $ Result :err msg
                    (:ok reply)
                      match (parse-ok-doc reply)
                        (:err msg)
                          on-done! $ Result :err msg
                        (:ok doc)
                          on-done! $ json->task doc
          :schema $ quote $ Fn Number
            Fn (Result TaskRecord String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'submit-auth! $ %{} 'CodeEntry
          :code $ quote $ defn submit-auth! (mode email password on-done!)
            fn-type $ Fn AuthMode String String
              Fn (Result AuthUser String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            let
                endpoint $ match mode
                  (:login) |/api/auth/login
                  (:register) |/api/auth/register
                payload $ .to-json $ JsonValue :object
                  {}
                    |email $ JsonValue :string email
                    |password $ JsonValue :string password
                hdrs $ [] $ HeaderPair :name |Content-Type :value |application/json
              fetch-same-origin! endpoint (shared/HttpMethod :post) hdrs (Some payload)
                fn (res)
                  fn-type $ Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
                  match res
                    (:err msg)
                      on-done! $ Result :err msg
                    (:ok reply)
                      match (parse-ok-doc reply)
                        (:err msg)
                          on-done! $ Result :err msg
                        (:ok doc)
                          on-done! $ json->auth-user doc
          :schema $ quote $ Fn AuthMode String String
            Fn (Result AuthUser String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
        'submit-logout! $ %{} 'CodeEntry
          :code $ quote $ defn submit-logout! (on-done!)
            fn-type $ Fn
              Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
              -> Unit
              :features :io :js-ffi :state
            fetch-same-origin! |/api/auth/logout (shared/HttpMethod :post) ([]) None $ fn (res)
              fn-type $ Fn (Result ApiTextReply String) (-> Unit) (:features :io :js-ffi :state)
              match res
                (:err msg)
                  on-done! $ Result :err msg
                (:ok reply)
                  if (:ok? reply)
                    on-done! $ Result :ok &unit
                    on-done! $ Result :err $ extract-api-error-message (:body reply) (:status reply)
          :schema $ quote $ Fn
            Fn (Result Unit String) (-> Unit) (:features :io :js-ffi :state)
            -> Unit
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.web-api $ :require (js-ffi.contract :as contract) (js-ffi.shared :as shared)
          wasi.app.domain :refer $ AdminSummary AuthUser HealthInfo TaskListPage TaskRecord extract-api-error-message json->admin-summary json->auth-user json->health-info json->task json->task-list-page
          wasi.app.web-types :refer $ AuthMode
    'wasi.app.web-types $ %{} 'FileEntry
      :defs $ {}
        'AppStore $ %{} 'CodeEntry
          :code $ quote $ defstruct AppStore
            :health $ Option HealthInfo
            :health-error $ Option String
            :user $ Option AuthUser
            :auth-checked Bool
            :auth-mode AuthMode
            :email-draft String
            :password-draft String
            :task-title-draft String
            :create-overdue Bool
            :tasks $ List TaskRecord
            :current-cursor $ Option String
            :next-cursor $ Option String
            :has-more Bool
            :admin-summary $ Option AdminSummary
            :busy Bool
            :error-banner $ Option String
            :notice-banner $ Option String
          :schema $ quote StructDef
        'AuthMode $ %{} 'CodeEntry
          :code $ quote $ defenum AuthMode (:login) (:register)
          :schema $ quote EnumDef
        'WebOp $ %{} 'CodeEntry
          :code $ quote $ defenum WebOp (:set-auth-mode AuthMode) (:set-email String) (:set-password String) (:submit-auth) (:logout) (:set-task-title String) (:toggle-overdue) (:create-task) (:start-task Number) (:complete-task Number) (:refresh-tasks) (:first-page) (:next-page) (:load-admin-summary) (:refresh-health) (:dismiss-banner)
          :schema $ quote EnumDef
        'apply-draft-op $ %{} 'CodeEntry
          :code $ quote $ defn apply-draft-op (store op)
            fn-type $ Fn AppStore WebOp $ -> AppStore
            match op
              (:set-auth-mode mode)
                -> store (assoc :auth-mode mode) (assoc :error-banner None) (assoc :notice-banner None)
              (:set-email email) (assoc store :email-draft email)
              (:set-password pw) (assoc store :password-draft pw)
              (:set-task-title title) (assoc store :task-title-draft title)
              (:toggle-overdue)
                assoc store :create-overdue $ not $ :create-overdue store
              (:dismiss-banner)
                -> store (assoc :error-banner None) (assoc :notice-banner None)
              _ store
          :schema $ quote $ Fn AppStore WebOp (-> AppStore)
          :tests $ [] $ %{} 'TestEntry (:name |draft-transitions)
            :code $ quote $ let
                s1 $ wasi.app.web-types/apply-draft-op wasi.app.web-types/initial-store $ wasi.app.web-types/WebOp :set-email |alice@example.com
                s2 $ wasi.app.web-types/apply-draft-op s1 $ wasi.app.web-types/WebOp :toggle-overdue
              assert= |alice@example.com $ :email-draft s2
              assert= true $ :create-overdue s2
            :tags $ #{} :pure
        'apply-task-page $ %{} 'CodeEntry
          :code $ quote $ defn apply-task-page (store cursor-used page)
            fn-type $ Fn AppStore (Option String) TaskListPage $ -> AppStore
            -> store
              assoc :tasks $ :items page
              assoc :current-cursor cursor-used
              assoc :next-cursor $ :next-cursor page
              assoc :has-more $ :has-more page
              assoc :busy false
              assoc :error-banner None
          :schema $ quote $ Fn AppStore (Option String) TaskListPage (-> AppStore)
        'initial-store $ %{} 'CodeEntry
          :code $ quote $ def initial-store
            AppStore :health None :health-error None :user None :auth-checked false :auth-mode (AuthMode :login) :email-draft | :password-draft | :task-title-draft | :create-overdue false :tasks ([]) :current-cursor None :next-cursor None :has-more false :admin-summary None :busy false :error-banner None :notice-banner None
          :schema $ quote AppStore
        'replace-task-in-list $ %{} 'CodeEntry
          :code $ quote $ defn replace-task-in-list (xs idx total updated acc)
            fn-type $ Fn (List TaskRecord) Number Number TaskRecord (List TaskRecord)
              -> $ List TaskRecord
            if (>= idx total) acc $ match (.get xs idx)
              (:none) acc
              (:some item)
                let
                    next-item $ if
                      = (:id item) (:id updated)
                      , updated item
                  recur xs (+ idx 1) total updated $ .append acc next-item
          :schema $ quote $ Fn (List TaskRecord) Number Number TaskRecord (List TaskRecord)
            -> $ List TaskRecord
        'upsert-store-task $ %{} 'CodeEntry
          :code $ quote $ defn upsert-store-task (store updated)
            fn-type $ Fn AppStore TaskRecord $ -> AppStore
            let
                xs $ :tasks store
                replaced $ replace-task-in-list xs 0 (.len xs) updated $ []
              -> store (assoc :tasks replaced) (assoc :busy false) (assoc :error-banner None)
          :schema $ quote $ Fn AppStore TaskRecord (-> AppStore)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.web-types $ :require
          wasi.app.domain :refer $ AdminSummary AuthUser HealthInfo TaskListPage TaskRecord
    'wasi.app.web-ui $ %{} 'FileEntry
      :defs $ {}
        'build-task-rows-loop $ %{} 'CodeEntry
          :code $ quote $ defn build-task-rows-loop (xs busy? idx total acc)
            fn-type $ Fn (List TaskRecord) Bool Number Number (List ChildPair)
              -> $ List ChildPair
            if (>= idx total) acc $ match (.get xs idx)
              (:none) acc
              (:some t)
                recur xs busy? (+ idx 1) total $ .append acc $ comp-task-row t busy?
          :schema $ quote $ Fn (List TaskRecord) Bool Number Number (List ChildPair)
            -> $ List ChildPair
        'comp-admin-card $ %{} 'CodeEntry
          :code $ quote $ defn comp-admin-card (store)
            fn-type $ Fn AppStore $ -> Element
            div
              {} $ :class-name |card
              div
                {} $ :class-name |row-wrap
                span
                  {} $ :class-name |card-title
                  <> "|Admin Summary (RBAC role = admin)"
                button
                  {} (:class-name |btn)
                    :disabled $ :busy store
                    :on-click $ fn (_e d!)
                      fn-type $ Fn RespoEvent
                        Fn WebOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ WebOp :load-admin-summary
                  <> "|Refresh Summary"
              match (:admin-summary store)
                (:none)
                  div
                    {} $ :class-name |muted
                    <> "|Click Refresh Summary to query /api/admin/summary."
                (:some s)
                  div
                    {} $ :class-name |stat-grid
                    comp-stat-box "|Total Users" $ :users-total s
                    comp-stat-box |Pending $ :tasks-pending s
                    comp-stat-box |Running $ :tasks-running s
                    comp-stat-box |Done $ :tasks-done s
                    comp-stat-box |Expired $ :tasks-expired s
                    comp-stat-box "|Cron Runs" $ :cron-runs-total s
                    comp-stat-box "|Cron Swept" $ :cron-swept-total s
          :schema $ quote $ Fn AppStore (-> Element)
        'comp-app $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-app (store)
            div
              {} $ :class-name |app-shell
              comp-header store
              comp-banners store
              match (:user store)
                (:none)
                  if (:auth-checked store) (comp-auth-panel store)
                    div
                      {} $ :class-name |card
                      span
                        {} $ :class-name |muted
                        <> "|Restoring HttpOnly session cookie..."
                (:some user)
                  div
                    {} $ :class-name |task-list
                    comp-tasks-workspace store
                    if (auth-user-admin? user)
                      Some $ comp-admin-card store
                      , None
          :schema $ quote $ Fn AppStore (-> Component) (:features :js-ffi)
        'comp-auth-panel $ %{} 'CodeEntry
          :code $ quote $ defn comp-auth-panel (store)
            fn-type $ Fn AppStore (-> Element) (:features :js-ffi)
            let
                is-login? $ match (:auth-mode store)
                  (:login) true
                  (:register) false
                login-btn-cls $ if is-login? "|btn btn-active" |btn
                reg-btn-cls $ if is-login? |btn "|btn btn-active"
                submit-label $ if is-login? "|Sign In" "|Create Account"
              div
                {} $ :class-name |card
                div
                  {} $ :class-name |row-wrap
                  span
                    {} $ :class-name |card-title
                    <> "|Session Authentication"
                  span
                    {} $ :class-name |muted
                    <> "|Argon2id + ChaCha20-Poly1305 HttpOnly Cookie sid"
                div
                  {} $ :class-name |row-wrap
                  button
                    {} (:class-name login-btn-cls)
                      :disabled $ :busy store
                      :on-click $ fn (_e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ WebOp :set-auth-mode $ AuthMode :login
                    <> |Login
                  button
                    {} (:class-name reg-btn-cls)
                      :disabled $ :busy store
                      :on-click $ fn (_e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ WebOp :set-auth-mode $ AuthMode :register
                    <> |Register
                div
                  {} $ :class-name |row-wrap
                  input $ {} (:class-name "|input input-grow") (:type |email) (:placeholder "|Email (e.g. alice@example.com)")
                    :value $ :email-draft store
                    :on-input $ fn (e d!)
                      fn-type $ Fn RespoEvent
                        Fn WebOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :js-ffi :state
                      d! $ WebOp :set-email $ read-event-value e
                  input $ {} (:class-name "|input input-grow") (:type |password) (:placeholder "|Password (min 8 characters)")
                    :value $ :password-draft store
                    :on-input $ fn (e d!)
                      fn-type $ Fn RespoEvent
                        Fn WebOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :js-ffi :state
                      d! $ WebOp :set-password $ read-event-value e
                  button
                    {} (:class-name "|btn btn-primary")
                      :disabled $ :busy store
                      :on-click $ fn (_e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ WebOp :submit-auth
                    <> submit-label
          :schema $ quote $ Fn AppStore (-> Element) (:features :js-ffi)
        'comp-banners $ %{} 'CodeEntry
          :code $ quote $ defn comp-banners (store)
            fn-type $ Fn AppStore $ -> (Option Element)
            match (:error-banner store)
              (:some err-msg)
                Some $ div
                  {} $ :class-name "|banner banner-err"
                  span ({}) (<> err-msg)
                  button
                    {} (:class-name |btn)
                      :on-click $ fn (_e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ WebOp :dismiss-banner
                    <> |Dismiss
              (:none)
                match (:notice-banner store)
                  (:none) None
                  (:some ok-msg)
                    Some $ div
                      {} $ :class-name "|banner banner-ok"
                      span ({}) (<> ok-msg)
                      button
                        {} (:class-name |btn)
                          :on-click $ fn (_e d!)
                            fn-type $ Fn RespoEvent
                              Fn WebOp (-> Unit) (:features :io :state)
                              -> Unit
                              :features :io :state
                            d! $ WebOp :dismiss-banner
                        <> |Dismiss
          :schema $ quote $ Fn AppStore
            -> $ Option Element
        'comp-header $ %{} 'CodeEntry
          :code $ quote $ defn comp-header (store)
            fn-type $ Fn AppStore $ -> Element
            let
                db-pill $ match (:health store)
                  (:some h)
                    if (:db-ok h)
                      span
                        {} $ :class-name "|pill pill-ok"
                        <> $ str "|DB Ready · " $ :timestamp-rfc3339 h
                      span
                        {} $ :class-name "|pill pill-offline"
                        <> "|DB Degraded"
                  (:none)
                    span
                      {} $ :class-name "|pill pill-offline"
                      <> $ match (:health-error store)
                        (:some _err) |Offline
                        (:none) "|Checking DB..."
                user-controls $ match (:user store)
                  (:none)
                    span
                      {} $ :class-name |muted
                      <> "|Guest session"
                  (:some u)
                    div
                      {} $ :class-name |row-wrap
                      span
                        {} $ :class-name |code-mono
                        <> $ :email u
                      span
                        {} $ :class-name "|pill pill-role"
                        <> $ :role u
                      button
                        {} (:class-name "|btn btn-danger")
                          :disabled $ :busy store
                          :on-click $ fn (_e d!)
                            fn-type $ Fn RespoEvent
                              Fn WebOp (-> Unit) (:features :io :state)
                              -> Unit
                              :features :io :state
                            d! $ WebOp :logout
                        <> |Logout
              div
                {} $ :class-name |topbar
                div ({})
                  div
                    {} $ :class-name |brand-title
                    <> |wasi-web-workflow
                  div
                    {} $ :class-name |brand-sub
                    <> "|Pure-Calcit Isomorphic SPA · Respo ESM + WASI HTTP 0.2 + Unionid ADT"
                div
                  {} $ :class-name |row-wrap
                  , db-pill
                    button
                      {} (:class-name |btn)
                        :disabled $ :busy store
                        :on-click $ fn (_e d!)
                          fn-type $ Fn RespoEvent
                            Fn WebOp (-> Unit) (:features :io :state)
                            -> Unit
                            :features :io :state
                          d! $ WebOp :refresh-health
                      <> "|Check Health"
                    , user-controls
          :schema $ quote $ Fn AppStore (-> Element)
        'comp-stat-box $ %{} 'CodeEntry
          :code $ quote $ defn comp-stat-box (label val)
            fn-type $ Fn String Number $ -> Element
            div
              {} $ :class-name |stat-box
              div
                {} $ :class-name |muted
                <> label
              div
                {} $ :class-name |stat-val
                <> $ str val
          :schema $ quote $ Fn String Number (-> Element)
        'comp-task-row $ %{} 'CodeEntry
          :code $ quote $ defn comp-task-row (task busy?)
            fn-type $ Fn TaskRecord Bool $ -> ChildPair
            let
                task-id $ :id task
                st $ :state task
                action-btn $ match st
                  (:pending)
                    Some $ button
                      {} (:class-name "|btn btn-primary") (:disabled busy?)
                        :on-click $ fn (_e d!)
                          fn-type $ Fn RespoEvent
                            Fn WebOp (-> Unit) (:features :io :state)
                            -> Unit
                            :features :io :state
                          d! $ WebOp :start-task task-id
                      <> "|Start Task"
                  (:running _attempt _worker)
                    Some $ button
                      {} (:class-name "|btn btn-primary") (:disabled busy?)
                        :on-click $ fn (_e d!)
                          fn-type $ Fn RespoEvent
                            Fn WebOp (-> Unit) (:features :io :state)
                            -> Unit
                            :features :io :state
                          d! $ WebOp :complete-task task-id
                      <> |Complete
                  (:done _ms) None
                  (:expired _ms) None
                due-note $ match (:due-at-ms task)
                  (:none) None
                  (:some due-ms)
                    Some $ span
                      {} $ :class-name "|muted code-mono"
                      <> $ str "|due: " due-ms |ms
              keyed-element (str task-id)
                div
                  {} $ :class-name |task-item
                  div ({})
                    div
                      {} $ :class-name |task-title
                      <> $ str |# task-id "| · " $ :title task
                    div
                      {} $ :class-name |row-wrap
                      span
                        {} $ :class-name $ state-pill-class st
                        <> $ task-state-label st
                      , due-note
                  div
                    {} $ :class-name |row-wrap
                    , action-btn
          :schema $ quote $ Fn TaskRecord Bool (-> ChildPair)
        'comp-tasks-workspace $ %{} 'CodeEntry
          :code $ quote $ defn comp-tasks-workspace (store)
            fn-type $ Fn AppStore (-> Element) (:features :js-ffi)
            let
                overdue-cls $ if (:create-overdue store) "|btn btn-active" |btn
                overdue-label $ if (:create-overdue store) "|Overdue ON (due = now - 1s)" "|Create as overdue (test Cron sweep)"
                tasks $ :tasks store
                rows $ build-task-rows-loop tasks (:busy store) 0 (.len tasks) ([])
                next-disabled? $ or (:busy store)
                  not $ :has-more store
                first-disabled? $ or (:busy store)
                  .none? $ :current-cursor store
              div
                {} $ :class-name |card
                div
                  {} $ :class-name |row-wrap
                  span
                    {} $ :class-name |card-title
                    <> "|Tasks Workspace (ADT State Machine)"
                  span
                    {} $ :class-name |muted
                    <> "|Idempotent writes + Unionid keyset cursor pagination"
                div
                  {} $ :class-name |row-wrap
                  input $ {} (:class-name "|input input-grow") (:type |text) (:placeholder "|New task title (1..200 chars)")
                    :value $ :task-title-draft store
                    :on-input $ fn (e d!)
                      fn-type $ Fn RespoEvent
                        Fn WebOp (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :js-ffi :state
                      d! $ WebOp :set-task-title $ read-event-value e
                  button
                    {} (:class-name overdue-cls)
                      :disabled $ :busy store
                      :on-click $ fn (_e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ WebOp :toggle-overdue
                    <> overdue-label
                  button
                    {} (:class-name "|btn btn-primary")
                      :disabled $ :busy store
                      :on-click $ fn (_e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ WebOp :create-task
                    <> "|Add Task"
                if (.empty? tasks)
                  div
                    {} $ :class-name |muted
                    <> "|No tasks on this page yet. Create one above."
                  keyed->
                    {} $ :class-name |task-list
                    , rows
                div
                  {} $ :class-name |row-wrap
                  button
                    {} (:class-name |btn)
                      :disabled $ :busy store
                      :on-click $ fn (_e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ WebOp :refresh-tasks
                    <> |Refresh
                  button
                    {} (:class-name |btn) (:disabled first-disabled?)
                      :on-click $ fn (_e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ WebOp :first-page
                    <> "|First Page"
                  button
                    {} (:class-name |btn) (:disabled next-disabled?)
                      :on-click $ fn (_e d!)
                        fn-type $ Fn RespoEvent
                          Fn WebOp (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ WebOp :next-page
                    <> "|Next Page ->"
          :schema $ quote $ Fn AppStore (-> Element) (:features :js-ffi)
        'read-event-value $ %{} 'CodeEntry
          :code $ quote $ defn read-event-value (e)
            fn-type $ Fn RespoEvent (-> String) (:features :js-ffi)
            let
                dom-ev $ :event e
              match
                js-nullish->option $ dom-ev :target
                (:none) |
                (:some target) (target :value)
          :schema $ quote $ Fn RespoEvent (-> String) (:features :js-ffi)
        'state-pill-class $ %{} 'CodeEntry
          :code $ quote $ defn state-pill-class (st)
            fn-type $ Fn TaskState $ -> String
            match st
              (:pending) "|pill pill-pending"
              (:running _attempt _worker) "|pill pill-running"
              (:done _ms) "|pill pill-done"
              (:expired _ms) "|pill pill-expired"
          :schema $ quote $ Fn TaskState (-> String)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns wasi.app.web-ui $ :require
          respo.core :refer $ <> button defcomp div input keyed-> keyed-element span
          respo.schema :refer $ ChildPair Component Element RespoEvent
          wasi.app.domain :refer $ AdminSummary AuthUser HealthInfo TaskRecord TaskState auth-user-admin? task-state-label
          wasi.app.web-types :refer $ AppStore AuthMode WebOp
