
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ :store reel
                states $ :states store
                content $ :content store
              div
                {} $ :style $ .merge ui/global ui/row
                textarea $ {} (:value content) (:placeholder |Content)
                  :style $ .merge ui/flex ui/textarea $ {} (:height 320)
                  :on-input $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn Op $ -> Unit
                      -> Unit
                    d! $ Op :content $ decode-map-as (:value e) 'String
                space-x |8px
                div
                  {} $ :style ui/flex
                  <> "|This is some content with code"
                  space-x |8px
                  button $ {} (:style ui/button) (:inner-text |run)
                    :on-click $ fn (e d!) (println content)
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control!
                  , None
          :schema $ quote $ Fn (reel.typed/State Op app.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require
          respo-ui.core :refer $ hsl
          respo-ui.core :as ui
          respo.core :refer $ defcomp >> <> div button textarea span
          respo.comp.space :refer $ space-x
          reel.comp.reel :refer $ comp-typed-reel
          app.config :refer $ dev?
          app.schema :refer $ Op
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main.css) (:cdn-url |https://cos-sh.tiye.me/Memkits/poet-grab/) (:cdn-folder |tiye.me:cdn/calcit-workflow) (:title |Calcit) (:icon |http://cdn.tiye.me/logo/mvc-works.png) (:storage-key |workflow) (:upload-folder |tiye.me:repo/mvc-works/calcit-workflow/)
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            reset! *reel $ typed/record-op updater @*reel op (generate-id!) (host/now-ms)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            match (js-ffi.browser/storage-get |workflow)
              (:some raw)
                match (try-parse-cirru-edn-as raw schema/Store)
                  (:ok store)
                    dispatch! $ schema/Op :hydrate-storage store
                  (:err message)
                    do
                      let
                          hud-err! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
                        hud-err! |error $ str |Storage-migration-failed: message
                      raise message
              (:none) &unit
            render-app!
            listen-devtools! |k on-control!
            js-ffi.browser/add-event-listener! |beforeunload $ fn (_) (persist-storage!)
            repeat! 60 persist-storage!
            println "|App started."
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target
            .unwrap $ dom/query-selector |.app
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control)
            reset! *reel $ typed/apply-control updater @*reel control
            , &unit
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            let
                store $ :store @*reel
              js-ffi.browser/storage-set! |workflow $ format-cirru-edn $ {}
                :states $ :states store
                :content $ :content store
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (clear-cache!)
            reset! *reel $ typed/refresh updater @*reel schema/store
            println "|Code updated."
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'repeat! $ %{} 'CodeEntry
          :code $ quote $ defn repeat! (duration cb)
            js-ffi.browser/set-interval! cb $ * 1000 duration
            , &unit
          :schema $ quote $ Fn Number
            Fn (-> Unit) (:features :state)
            -> Unit
            :features :js-ffi :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.updater :refer $ updater
          app.schema :as schema
          reel.util :refer $ listen-devtools!
          reel.typed :as typed
          js-ffi.shared :as host
          respo.ffi.browser :as dom
          app.config :as config
          |bottom-tip :default hud!
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op (:content String) (:hydrate-storage Store)
          :schema $ quote EnumDef
        'StateValue $ %{} 'CodeEntry
          :code $ quote $ defunion StateValue Bool Number String Tag (List respo.schema/CoordKey) (Map respo.schema/CoordKey StateValue)
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store (:content String)
            :states $ Map respo.schema/CoordKey app.schema/StateValue
          :schema $ quote StructDef
        'decode-store $ %{} 'CodeEntry
          :code $ quote $ defn decode-store (raw)
            decode-map-as
              match (try-struct->map raw)
                (:some m) m
                (:none) raw
              , Store
          :schema $ quote $ Fn Input (-> Store) (:generics Input) (:open :decode)
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :content | :states $ {}
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:content value) (assoc store :content value)
              (:hydrate-storage data) data
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ []
            %{} 'TestEntry (:name |content-update)
              :code $ quote $ let
                  updated $ updater app.schema/store (app.schema/Op :content |hello) |test 0
                assert= |hello $ :content updated
                assert= (:states app.schema/store) (:states updated)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |hydrate-storage)
              :code $ quote $ let
                  saved $ {}
                    :states $ {}
                    :content |saved
                  decoded $ app.schema/decode-store saved
                  updated $ updater app.schema/store (app.schema/Op :hydrate-storage decoded) |test 0
                assert= |saved $ :content updated
                assert= decoded $ app.schema/decode-store decoded
              :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater
