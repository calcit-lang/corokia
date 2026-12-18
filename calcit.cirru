
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |corokia
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'corokia.main/main!) (:mode :native) (:reload-fn 'corokia.main/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ [] |calcit-paint/
      :type-slots $ {}
  :files $ {}
    'corokia.comp $ %{} 'FileEntry
      :defs $ {}
        'TabId $ %{} 'CodeEntry
          :doc "|Tab identifiers supported by the existing turn-tag selection callback."
          :code $ quote $ defunion TabId Tag String Symbol
          :examples $ []
          :schema $ quote UnionDef
        'angle-45 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def angle-45 (&/ &PI 5)
          :examples $ []
          :schema $ quote Number
        'c-length $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn c-length (point)
            assert "|point in a list" $ and (list? point)
              number? $
                first point
                , .unwrap
              number? $
                last point
                , .unwrap
            let
                x $
                  first point
                  , .unwrap
                y $
                  last point
                  , .unwrap
              sqrt $ &+ (pow x 2) (pow y 2)
          :examples $ []
          :schema $ quote $ Fn (List Number) (-> Number) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |computes-three-four-five)
            :code $ quote $ assert= 5
              c-length $ [] 3 4
        'comp-arrow $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-arrow (states from to on-change arg)
            let
                options $ .unwrap-or arg $ {}
                defaults $ {} (:radius 6) (:render-text false)
                direction $ c- from to
                length $ c-length direction
                unit $ c* direction $ [] (&/ 12 length) 0
                branch-a $ c* unit $ [] (cos angle-45) (sin angle-45)
                branch-b $ c* unit $ []
                  cos $ &- 0 angle-45
                  sin $ &- 0 angle-45
              {}
                :children $ {}
                  :from $ comp-drag-point (>> states :from) from
                    fn (point d!)
                      if (fn? on-change) (on-change point to d!) (raise "|expects arrow on-change function")
                    Some $ .merge defaults options
                  :to $ comp-drag-point (>> states :to) to
                    fn (point d!)
                      if (fn? on-change) (on-change from point d!) (raise "|expects arrow on-change function")
                    Some $ .merge defaults options
                :actions $ {}
                :render $ fn (dict)
                  g
                    select-keys options $ [] :position
                    []
                      .unwrap $ open-field dict :from
                      .unwrap $ open-field dict :to
                      ops
                        {} (:line-width 1)
                          :line-color $ [] 0 0 100
                        Some $ [] ([] :move-to from) ([] :line-to to)
                          [] :line-to $ c+ to branch-a
                          [] :line-to to
                          [] :line-to $ c+ to branch-b
          :examples $ []
          :schema $ quote $ Fn (Map Tag S) (List Number) (List Number)
            Fn (List Number) (List Number)
              Fn corokia.main/DispatchOp Dynamic $ -> Unit
              -> R
            Option $ Map Tag Dynamic
            -> $ Map Tag Dynamic
            :generics S R
            :open :decode
        'comp-drag-point $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-drag-point (states position on-change arg)
            let
                cursor $ &let
                  cursor-value $ .unwrap-or (open-field states :cursor) ([])
                  if (list? cursor-value)
                    decode-map-as cursor-value $ List Tag
                    raise "|expects cursor in a list"
                state $ decode-map-as
                  .unwrap-or (open-field states :data)
                    {} $ :initial-position position
                  Map Tag Dynamic
                options $ .unwrap-or arg $ {}
              assert "|expects states" $ map? states
              assert "|expects position in a list" $ list? position
              assert "|expects on-change function" $ fn? on-change
              {}
                :children $ {}
                :render $ fn (dict)
                  let
                      area $ touch-area :drag cursor $ Some
                        .merge
                          {} (:radius 8)
                            :fill-color $ [] 20 80 90
                          dissoc options :render-text
                      renderer $ .unwrap-or (open-field options :render-text) :corokia/default-label
                      content $ cond
                          fn? renderer
                          let
                              rendered $ renderer position
                            if (nil? rendered) None $ Some rendered
                        (if (bool? renderer) (not renderer) false)
                          , None
                        true $ Some $ str "|("
                          .unwrap $ first position
                          , |,
                            .unwrap $ last position
                            , "|)"
                    match content
                      (:none)
                        g
                          {} $ :position position
                          [] area $ corokia.core/host-nil
                      (:some label)
                        g
                          {} $ :position position
                          [] area $ if (string? label)
                            text label $ Some $ .merge (dissoc options :render-text)
                              {}
                                :color $ .unwrap-or (open-field options :font-color) ([] 0 0 100 0.7)
                                :position $ [] 16 0
                            raise "|expects drag label renderer to return String or nil"
                :actions $ {} $ :drag
                  fn (e d!)
                    fn-type $ Fn Dynamic
                      Fn corokia.main/DispatchOp Dynamic $ -> Unit
                      -> Unit
                    &let
                      t $ .unwrap-or (open-field e :type) :corokia/no-event
                      when (corokia.core/tag-equal? t :mouse-down)
                        d! cursor $ assoc state :initial-position position
                      when (corokia.core/tag-equal? t :mouse-move)
                        on-change
                          c+
                            &let
                              initial $ .unwrap-or (open-field state :initial-position) false
                              if (list? initial)
                                .map initial $ fn (v)
                                  match (try-decode-map-as v Number)
                                    (:ok n) n
                                    (:err _) (raise "|expects numeric drag position")
                                raise "|expects initial drag position List"
                            .map
                              []
                                .unwrap-or (open-field e :dx) 0
                                .unwrap-or (open-field e :dy) 0
                              fn (v)
                                match (try-decode-map-as v Number)
                                  (:ok n) n
                                  (:err _) (raise "|expects numeric drag position")
                          , d!
                    , &unit
          :examples $ []
          :schema $ quote $ Fn (Map Tag S) (List Number)
            Fn (List Number)
              Fn corokia.main/DispatchOp Dynamic $ -> Unit
              -> R
            Option $ Map Tag Dynamic
            -> $ Map Tag Dynamic
            :generics S R
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |optional-drag-label)
              :code $ quote $ let
                  label $ fn (options)
                    let
                        component $ comp-drag-point ({}) ([] 1 2)
                          fn (p d) &unit
                          Some options
                      .unwrap $ last $ decode-map-as
                        .unwrap $ open-field
                          .unwrap $ open-field component :tree
                          , :children
                        List Dynamic
                assert= (corokia.core/host-nil)
                  label $ {} $ :render-text false
                assert= (corokia.core/host-nil)
                  label $ {} $ :render-text
                    fn (p) (corokia.core/host-nil)
                assert= "|(1,2)" $ .unwrap $ open-field
                  label $ {}
                  , :text
                assert= |custom $ .unwrap $ open-field
                  label $ {} $ :render-text
                    fn (p) |custom
                  , :text
              :tags $ #{} :unit
            %{} 'TestEntry (:name |no-renderer-in-scene)
              :code $ quote $ let
                  component $ comp-drag-point ({}) ([] 1 2)
                    fn (p d) &unit
                    Some $ {} (:radius 12)
                      :render-text $ fn (p) |custom
                  tree $ .unwrap $ open-field component :tree
                  children $ decode-map-as
                    .unwrap $ open-field tree :children
                    List Dynamic
                  area $ decode-map-as
                    .unwrap $ first children
                    Map Tag Dynamic
                  label $ decode-map-as
                    .unwrap $ last children
                    Map Tag Dynamic
                assert= false $ contains? area :render-text
                assert= false $ contains? label :render-text
                assert= 12 $ .unwrap $ get area :radius
                assert= |custom $ .unwrap $ get label :text
              :tags $ #{} :unit
            %{} 'TestEntry (:name |drag-action-numeric-values)
              :code $ quote $ let
                  changes $ ref $ [] 0 0
                  component $ comp-drag-point
                    {} $ :data $ {}
                      :initial-position $ [] 1 2
                    [] 1 2
                    fn (position d!) (reset! changes position) &unit
                    , None
                  action $ .unwrap $ open-field
                    .unwrap $ open-field component :actions
                    , :drag
                  dispatch! $ fn (cursor data) &unit
                if (fn? action)
                  do
                    action
                      {} (:type :mouse-move) (:dx 0) (:dy 3)
                      , dispatch!
                    assert= ([] 1 5) @changes
                  raise "|missing drag action"
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|expects numeric drag position") (:name |drag-action-rejects-non-numeric-position)
              :code $ quote $ let
                  changes $ ref $ [] 0 0
                  component $ comp-drag-point
                    {} $ :data $ {}
                      :initial-position $ [] 1 2
                    [] 1 2
                    fn (position d!) (reset! changes position) &unit
                    , None
                  action $ .unwrap $ open-field
                    .unwrap $ open-field component :actions
                    , :drag
                  dispatch! $ fn (cursor data) &unit
                if (fn? action)
                  action
                    {} (:type :mouse-move) (:dx false) (:dy 3)
                    , dispatch!
                  raise "|missing drag action"
              :tags $ #{} :unit
        'comp-slider $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-slider (states value on-change arg)
            let
                cursor $ &let
                  cursor-value $ .unwrap $ open-field states :cursor
                  if (list? cursor-value)
                    decode-map-as cursor-value $ List Tag
                    raise "|expects cursor in a list"
                options $ merge
                  {} (:precision 2) (:unit 1) (:title |Slider)
                    :position $ [] 0 0
                  present-fields $ .unwrap-or arg $ {}
                position $ .unwrap $ get options :position
                state $ decode-map-as
                  .unwrap-or (open-field states :data) ({})
                  Map Tag Dynamic
              assert "|expects states in map" $ map? states
              assert "|expects position in a list" $ list? position
              assert "|expects a number value" $ number? value
              assert "|expects on-change function" $ fn? on-change
              {}
                :children $ {}
                :render $ fn (dict)
                  g position $ []
                    touch-area :slide cursor $ Some $ {} (:radius 8)
                      :fill-color $ [] 0 80 70
                      :position $ [] 20 20
                      :line-color $ [] 0 0 100
                    text
                      str
                        .unwrap $ open-field options :title
                        , "|: " $ &number:format (assert-type value Number)
                          decode-map-as
                            .unwrap $ open-field options :precision
                            , 'Number
                      Some $ {}
                        :color $ [] 0 0 100 0.7
                        :position $ [] 12 0
                :actions $ {} $ :slide
                  fn (e d!)
                    fn-type $ Fn Dynamic
                      Fn corokia.main/DispatchOp Dynamic $ -> Unit
                      -> Unit
                    match
                      .unwrap-or (open-field e :type) :corokia/no-event
                      :mouse-move $ on-change
                        +
                          match
                            try-decode-map-as
                              .unwrap-or (open-field state :v0) false
                              , Number
                            (:ok n) n
                            (:err _) (raise "|expects numeric slider field")
                          *
                            -
                              match
                                try-decode-map-as
                                  .unwrap-or (open-field e :x) false
                                  , Number
                                (:ok n) n
                                (:err _) (raise "|expects numeric slider field")
                              match
                                try-decode-map-as
                                  .unwrap-or (open-field state :x0) false
                                  , Number
                                (:ok n) n
                                (:err _) (raise "|expects numeric slider field")
                            match
                              try-decode-map-as
                                .unwrap-or (open-field options :unit) false
                                , Number
                              (:ok n) n
                              (:err _) (raise "|expects numeric slider field")
                        , d!
                      :mouse-down $ d! cursor $ -> state (assoc :v0 value)
                        assoc :x0 $ .unwrap $ open-field e :x
                    , &unit
          :examples $ []
          :schema $ quote $ Fn (Map Tag S) Number
            Fn Number
              Fn corokia.main/DispatchOp Dynamic $ -> Unit
              -> R
            Option $ Map Tag Dynamic
            -> $ Map Tag Dynamic
            :generics S R
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |slider-action-numeric-values)
              :code $ quote $ let
                  changes $ ref 0
                  component $ comp-slider
                    {}
                      :cursor $ []
                      :data $ {} (:v0 0) (:x0 10)
                    , 0
                      fn (value d!) (reset! changes value) &unit
                      Some $ {} $ :unit 2
                  action $ .unwrap $ open-field
                    .unwrap $ open-field component :actions
                    , :slide
                  dispatch! $ fn (cursor data) &unit
                if (fn? action)
                  do
                    action
                      {} (:type :mouse-move) (:x 13)
                      , dispatch!
                    assert= 6 @changes
                  raise "|missing slider action"
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|expects numeric slider field") (:name |slider-action-rejects-non-numeric-field)
              :code $ quote $ let
                  changes $ ref 0
                  component $ comp-slider
                    {}
                      :cursor $ []
                      :data $ {} (:v0 0) (:x0 10)
                    , 0
                      fn (value d!) (reset! changes value) &unit
                      Some $ {} $ :unit 2
                  action $ .unwrap $ open-field
                    .unwrap $ open-field component :actions
                    , :slide
                  dispatch! $ fn (cursor data) &unit
                if (fn? action)
                  action
                    {} (:type :mouse-move) (:x false)
                    , dispatch!
                  raise "|missing slider action"
              :tags $ #{} :unit
        'comp-tabs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-tabs (states tab tabs on-change arg)
            let
                cursor $ &let
                  cursor-value $ .unwrap $ open-field states :cursor
                  if (list? cursor-value) cursor-value $ raise "|expects cursor in a list"
                options $ .merge
                  {}
                    :font-color $ [] 0 0 100
                    :fill-color $ [] 0 0 100 0.2
                    :line-color $ [] 0 0 50
                    :font-size 13
                  .unwrap-or arg $ {}
                dx $ decode-map-as
                  .unwrap-or (open-field options :dx) 40
                  , 'Number
                dy $ .unwrap-or (open-field options :dy) 12
              {}
                :children $ {}
                :render $ fn (dict)
                  g ({})
                    -> tabs $ map-indexed $ fn (idx info)
                      g
                        {} $ :position $ []
                          &+ dx $ &* idx $ &+ 12 (&* 2 dx)
                          , 20
                        []
                          touch-area :select cursor $ Some $ {} (:data info) (:dx dx) (:dy dy)
                            :fill-color $ .unwrap $ get options :fill-color
                            :line-color $ .unwrap $ get options :line-color
                          text (tab-label info)
                            Some $ .merge
                              {} (:align :center)
                                :position $ [] 0 0
                                :size $ .unwrap $ get options :font-size
                                :color $ .unwrap $ get options :font-color
                              select-keys options $ [] :font-face
                :actions $ {} $ :select
                  fn (e d!)
                    fn-type $ Fn Dynamic
                      Fn corokia.main/DispatchOp Dynamic $ -> Unit
                      -> Unit
                    when
                      corokia.core/tag-equal?
                        .unwrap-or (open-field e :type) :corokia/no-event
                        , :mouse-down
                      if (fn? on-change)
                        on-change
                          match
                            decode-map-as
                              .unwrap $ open-field e :data
                              , TabId
                            (Tag value) value
                            (String value) (to-tag value)
                            (Symbol value)
                              to-tag $ to-string value
                          , d!
                        raise "|expects tab on-change function"
                    , &unit
          :examples $ []
          :schema $ quote $ Fn (Map Tag S) Selected (List TabId)
            Fn Tag
              Fn corokia.main/DispatchOp Dynamic $ -> Unit
              -> R
            Option $ Map Tag Dynamic
            -> $ Map Tag Dynamic
            :generics S Selected R
            :open :decode
        'tab-label $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn tab-label (id)
            match id
              (Tag value) (to-string value)
              (String value) value
              (Symbol value) (to-string value)
          :examples $ []
          :schema $ quote $ Fn TabId (-> String)
          :tests $ [] $ %{} 'TestEntry (:name |keeps-string-labels-and-removes-symbol-prefixes)
            :code $ quote $ do
              assert= |cat $ tab-label |cat
              assert= |bat $ tab-label |bat
              assert= "|中文😀" $ tab-label "|中文😀"
              assert= |main $ tab-label :main
              assert= |main $ tab-label 'main
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns corokia.comp
          :require
            corokia.core :refer $ defcomp g touch-area text ops >> open-field present-fields
            corokia.complex :refer $ c+ c- c*
    'corokia.comp.container $ %{} 'FileEntry
      :defs $ {}
        '*memo-cache $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *memo-cache ({})
          :examples $ []
          :schema $ quote $ Ref
            Map Tag $ Map Dynamic $ Map Tag Dynamic
            :open :reflect
        'clear-memo-cache! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn clear-memo-cache! ()
            reset! *memo-cache $ {}
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (store)
            let
                states $ decode-map-as
                  .unwrap $ open-field store :states
                  Map Tag Dynamic
                cursor $ decode-map-as
                  .unwrap-or (open-field states :cursor) ([])
                  List Tag
                state $ decode-map-as
                  .unwrap-or (open-field states :data)
                    {} (:tab :slider)
                      :point-d $ [] 20 20
                      :slider-v 0
                  Map Tag Dynamic
                tab $ .unwrap-or (open-field state :tab) :corokia/no-tab
                tab-tag $ if (tag? tab)
                  Some $ decode-map-as tab 'Tag
                  , None
              {}
                :children $ {}
                  :main $ if
                    or
                      = tab-tag $ Some :main
                      nil? tab
                    memo1 :data-list comp-data-list $ >> states :main
                    g ({}) ([])
                  :tabs $ comp-tabs (>> states :tabs) tab ([] :main :rotate :cycloid :drag-demo :slider :keydown :image)
                    fn (new-tab d!)
                      d! cursor $ assoc state :tab new-tab
                  :rotate $ if
                    = tab-tag $ Some :rotate
                    memo0 :demo-rotate comp-demo-rotate
                    g ({}) ([])
                  :cycloid $ if
                    = tab-tag $ Some :cycloid
                    memo0 :demo-cycloid comp-demo-cycloid
                    g ({}) ([])
                  :drag-demo $ if
                    = tab-tag $ Some :drag-demo
                    comp-drag-demo $ >> states :drag-demo
                    g ({}) ([])
                  :slider $ if
                    = tab-tag $ Some :slider
                    comp-slider (>> states :slider)
                      decode-map-as
                        .unwrap-or (open-field state :slider-v) 10
                        , 'Number
                      fn (v d!) (; println "|slider change:" v)
                        d! cursor $ assoc state :slider-v v
                      Some $ {} (:unit 0.1)
                        :position $ [] 0 40
                        :title |demo
                    g ({}) ([])
                  :keydown $ if
                    = tab-tag $ Some :keydown
                    comp-keydown $ >> states :keydown
                    g ({}) ([])
                  :image $ if
                    = tab-tag $ Some :image
                    image $ {} (:file-path |assets/calcit.png) (:x 100) (:y 200) (:w 100) (:h 100)
                    g ({}) ([])
                :render $ fn (dict)
                  g ({})
                    []
                      .unwrap $ open-field dict :tabs
                      g
                        {} $ :position $ [] 80 80
                        []
                          .unwrap $ open-field dict :main
                          .unwrap $ open-field dict :rotate
                          .unwrap $ open-field dict :cycloid
                          .unwrap $ open-field dict :slider
                          .unwrap $ open-field dict :drag-demo
                          .unwrap $ open-field dict :keydown
                          .unwrap $ open-field dict :image
                :actions $ {}
          :examples $ []
          :schema $ quote $ Fn (Map Tag T)
            -> $ Map Tag Dynamic
            :generics T
            :features :state
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |render-tabs-with-option-lookups)
            :code $ quote $ each ([] :main :rotate :cycloid :drag-demo :slider :keydown :image)
              fn (tab)
                let
                    tree $ corokia.core/get-shape-tree $ comp-container
                      {} $ :states $ {}
                        :data $ {} $ :tab tab
                    children $ decode-map-as
                      .unwrap $ open-field tree :children
                      List Dynamic
                    tabs $ .unwrap $ first children
                    content $ .unwrap $ nth children 1
                    index $ .unwrap $ get
                      {} (:main 0) (:rotate 1) (:cycloid 2) (:slider 3) (:drag-demo 4) (:keydown 5) (:image 6)
                      , tab
                    content-children $ decode-map-as
                      .unwrap $ open-field content :children
                      List Dynamic
                    selected $ .unwrap $ nth content-children index
                  assert= :group $ .unwrap $ open-field tabs :type
                  assert=
                    if (= tab :image) :image :group
                    .unwrap $ open-field selected :type
                  assert= ([]) (calcit-paint.core/validate-scene tree)
        'comp-counter $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-counter (states x)
            let
                cursor $ decode-map-as
                  .unwrap $ open-field states :cursor
                  List Tag
                state $ .unwrap-or (open-field states :data)
                  {} $ :count 0
              {}
                :children $ {}
                :render $ fn (dict)
                  g
                    {} $ :position $ [] 0 (* x 30)
                    []
                      touch-area :dec cursor $ Some $ {} (:radius 10)
                        :fill-color $ [] 200 80 90
                      touch-area :inc cursor $ Some $ {} (:radius 10)
                        :position $ [] 80 0
                        :fill-color $ [] 200 80 90
                      text |- $ Some $ {} (:align :center)
                        :position $ [] 0 0
                      text
                        str x |: $ .unwrap-or (open-field state :count) |nil
                        Some $ {} (:align :center)
                          :position $ [] 40 0
                      text |+ $ Some $ {} (:align :center)
                        :position $ [] 80 0
                :actions $ {}
                  :inc $ fn (e d!)
                    when
                      corokia.core/tag-equal?
                        .unwrap-or (open-field e :type) :corokia/no-event
                        , :mouse-down
                      d! cursor $ update
                        decode-map-as state $ Map Tag Dynamic
                        , :count $ fn (n)
                          inc $ decode-map-as n 'Number
                  :dec $ fn (e d!)
                    when
                      corokia.core/tag-equal?
                        .unwrap-or (open-field e :type) :corokia/no-event
                        , :mouse-down
                      d! cursor $ update
                        decode-map-as state $ Map Tag Dynamic
                        , :count $ fn (n)
                          dec $ decode-map-as n 'Number
          :examples $ []
          :schema $ quote $ Fn (Map Tag T) Number
            -> $ Map Tag Dynamic
            :generics T
            :open :decode
        'comp-data-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-data-list (states)
            let
                cursor $ .unwrap $ open-field states :cursor
                state $ .unwrap-or (open-field states :data)
                  {} $ :size 0
              {}
                :children $ .merge $ let
                    init $ {}
                  foldl (range 3) init $ fn (acc x)
                    let
                        k $ to-tag $ str |task- x
                      assoc acc k $ comp-counter (>> states k) x
                :render $ fn (dict)
                  g ({})
                    []
                      text
                        str "|Size: " $ .unwrap-or (open-field state :size) |nil
                        Some $ {} (:align :center)
                          :position $ [] 20 20
                      g ([] 40 60)
                        -> (range 3)
                          .map $ fn (x)
                            .unwrap $ open-field dict $ to-tag (str |task- x)
                      g ({})
                        []
                          circle 20 $ Some $ {}
                            :fill-color $ [] 0 0 100 0.4
                            :line-color $ [] 200 80 90
                            :position $ [] 100 200
                          rect ([] 40 40)
                            Some $ {}
                              :position $ [] 100 150
                              :fill-color $ [] 0 0 100 0.4
                              :line-color $ [] 200 80 90
                      ops $ {}
                        :path $ []
                          [] :bezier3-to ([] 30 40) ([] 130 40) ([] 30 240)
                          [] :bezier3-to ([] 70 40) ([] 130 80) ([] 20 40)
                        :position $ [] 100 0
                        :line-width 1
                        :line-color $ [] 300 80 80
                        :fill-color $ [] 0 0 100 0.2
                :actions $ {}
          :examples $ []
          :schema $ quote $ Fn (Map Tag T)
            -> $ Map Tag Dynamic
            :generics T
            :open :decode
        'comp-demo-cycloid $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-demo-cycloid ()
            {}
              :children $ {}
              :render $ fn (dict)
                let
                    n 600
                    t1 3
                    t2 $ / 40 5
                    v 0.02
                    radius 200
                    r2 $ / radius t1
                    v2 $ * v t2
                  g
                    {} $ :pure-shape? true
                    [] $ polyline
                      -> (range n)
                        .map $ fn (x)
                          c+
                            c* ([] radius 0)
                              rad-point $ * v x
                            c* ([] r2 0)
                              rad-point $ * v2 x
                      Some $ {}
                        :position $ [] 300 300
                        :color $ [] 0 80 60
                        :width 2
                        :join :round
                        :cap :round
              :actions $ {}
          :examples $ []
          :schema $ quote $ Fn
            -> $ Map Tag Dynamic
            :open :decode
        'comp-demo-rotate $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-demo-rotate ()
            {}
              :children $ {}
              :render $ fn (dict)
                let
                    b0 20
                    r0 1.6
                    r1 $ / 1.48 3
                  g
                    {} $ :pure-shape? true
                    [] $ polyline
                      -> (range 200)
                        .map $ fn (x)
                          c*
                            []
                              + b0 $ * r0 x
                              , 0
                            rad-point $ * &PI r1 x
                      Some $ {}
                        :position $ [] 360 280
                        :color $ [] 0 30 80
                        :width 2
                        :cap :round
                        :join :round
              :actions $ {}
          :examples $ []
          :schema $ quote $ Fn
            -> $ Map Tag Dynamic
            :open :decode
        'comp-drag-demo $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-drag-demo (states)
            let
                cursor $ decode-map-as
                  .unwrap $ open-field states :cursor
                  List Tag
                state $ decode-map-as
                  .unwrap-or (open-field states :data)
                    {}
                      :p $ [] 20 20
                      :from $ [] 10 10
                      :to $ [] 40 40
                  Map Tag Dynamic
              {}
                :children $ {}
                  :p $ comp-drag-point (>> states :p)
                    decode-map-as
                      .unwrap-or (open-field state :p) ([] 0 0)
                      List Number
                    fn (new-position d!)
                      d! cursor $ assoc state :p new-position
                    Some $ {}
                  :arrow $ comp-arrow (>> states :arrow)
                    decode-map-as
                      .unwrap $ open-field state :from
                      List Number
                    decode-map-as
                      .unwrap $ open-field state :to
                      List Number
                    fn (from to d!)
                      d! cursor $ -> state (assoc :from from) (assoc :to to)
                    Some $ {}
                      :line-color $ [] 200 80 70
                      :line-width 2
                :actions $ {}
                :render $ fn (dict)
                  g ({})
                    []
                      .unwrap $ open-field dict :p
                      g
                        {} $ :position $ [] 0 100
                        [] $ .unwrap $ open-field dict :arrow
          :examples $ []
          :schema $ quote $ Fn (Map Tag T)
            -> $ Map Tag Dynamic
            :generics T
            :open :decode
        'comp-keydown $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-keydown (states)
            let
                cursor $ decode-map-as
                  .unwrap $ open-field states :cursor
                  List Tag
                state $ .unwrap-or (open-field states :data)
                  {} $ :times 0
              {}
                :children $ {}
                :render $ fn (dict)
                  g ({})
                    []
                      text
                        str "|press up times..: " $ .unwrap-or (open-field state :times) |nil
                        Some $ {} $ :position ([] 100 100)
                      key-listener |Up :inc cursor
                      key-listener |Down :dec cursor
                :actions $ {}
                  :inc $ fn (e d!)
                    if
                      corokia.core/tag-equal?
                        .unwrap-or (open-field e :type) :corokia/no-event
                        , :key-down
                      d! cursor $ update
                        decode-map-as state $ Map Tag Dynamic
                        , :times $ fn (n)
                          inc $ decode-map-as n 'Number
                    , &unit
                  :dec $ fn (e d!)
                    if
                      corokia.core/tag-equal?
                        .unwrap-or (open-field e :type) :corokia/no-event
                        , :key-down
                      d! cursor $ update
                        decode-map-as state $ Map Tag Dynamic
                        , :times $ fn (n)
                          dec $ decode-map-as n 'Number
                    , &unit
          :examples $ []
          :schema $ quote $ Fn (Map Tag T)
            -> $ Map Tag Dynamic
            :generics T
            :open :decode
        'memo0 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn memo0 (k f)
            let
                slot $ &map:get @*memo-cache k
                hit $ match slot
                  (:some m) (&map:get m :zero)
                  (:none) None
              match hit
                (:some value) value
                (:none)
                  let
                      value $ f
                      m $ .unwrap-or (&map:get @*memo-cache k) ({})
                    reset! *memo-cache $ assoc @*memo-cache k $ assoc m :zero value
                    , value
          :examples $ []
          :schema $ quote $ Fn Tag
            Fn $ -> $ Map Tag Dynamic
            -> $ Map Tag Dynamic
            :features :state
            :open :reflect
        'memo1 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn memo1 (k f arg)
            let
                slot $ &map:get @*memo-cache k
                hit $ match slot
                  (:some m) (&map:get m arg)
                  (:none) None
              match hit
                (:some value) value
                (:none)
                  let
                      value $ f arg
                    reset! *memo-cache $ assoc @*memo-cache k $ assoc ({}) arg value
                    , value
          :examples $ []
          :schema $ quote $ Fn Tag
            Fn (Map Tag Dynamic)
              -> $ Map Tag Dynamic
            Map Tag Dynamic
            -> $ Map Tag Dynamic
            :features :state
            :open :reflect
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns corokia.comp.container
          :require
            corokia.core :refer $ g >> defcomp circle rect text touch-area key-listener polyline ops image open-field
            corokia.comp :refer $ comp-drag-point comp-slider comp-arrow comp-tabs
            corokia.complex :refer $ c+ c- c* rad-point
    'corokia.complex $ %{} 'FileEntry
      :defs $ {}
        'c* $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn c* (p1 p2)
            []
              &-
                &*
                    first p1
                    , .unwrap
                  (first p2) .unwrap
                &*
                    last p1
                    , .unwrap
                  (last p2) .unwrap
              &+
                &*
                    first p1
                    , .unwrap
                  (last p2) .unwrap
                &*
                    last p1
                    , .unwrap
                  (first p2) .unwrap
          :examples $ []
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ Tuple Number Number
          :tests $ [] $ %{} 'TestEntry (:name |multiplies-complex-pairs)
            :code $ quote $ assert= ([] -5 10)
              c* ([] 1 2) ([] 3 4)
        'c+ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn c+ (p1 p2)
            []
              &+
                  first p1
                  , .unwrap
                (first p2) .unwrap
              &+
                  last p1
                  , .unwrap
                (last p2) .unwrap
          :examples $ []
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ Tuple Number Number
          :tests $ [] $ %{} 'TestEntry (:name |adds-pairs)
            :code $ quote $ assert= ([] 4 6)
              c+ ([] 1 2) ([] 3 4)
        'c- $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn c- (p1 p2)
            []
              &-
                  first p1
                  , .unwrap
                (first p2) .unwrap
              &-
                  last p1
                  , .unwrap
                (last p2) .unwrap
          :examples $ []
          :schema $ quote $ Fn (List Number) (List Number)
            -> $ Tuple Number Number
          :tests $ [] $ %{} 'TestEntry (:name |subtracts-pairs)
            :code $ quote $ assert= ([] -2 -2)
              c- ([] 1 2) ([] 3 4)
        'rad-point $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn rad-point (x)
            [] (cos x) (sin x)
          :examples $ []
          :schema $ quote $ Fn Number
            -> $ Tuple Number Number
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns corokia.complex
    'corokia.core $ %{} 'FileEntry
      :defs $ {}
        '*tree-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *tree-state ({})
          :examples $ []
          :schema $ quote $ Ref Dynamic (:open :reflect)
        '>> $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn >> (states k)
            let
                parent-cursor $ decode-map-as
                  .unwrap-or (open-field states :cursor) ([])
                  List Tag
                branch $ .unwrap-or (open-field states k) ({})
              assoc
                decode-map-as branch $ Map Tag Dynamic
                , :cursor $ append parent-cursor k
          :examples $ []
          :schema $ quote $ Fn (Map Tag Field) Tag
            -> $ Map Tag Dynamic
            :generics Field
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |legacy-empty-branch)
            :code $ quote $ do
              assert=
                {} $ :cursor $ [] :child
                >>
                  {} $ :child $ host-nil
                  , :child
              assert=
                {} $ :cursor $ [] :child
                >> ({}) :child
              assert=
                {}
                  :cursor $ [] :child
                  :flag false
                >>
                  {} $ :child $ {} (:flag false)
                  , :child
        'ListenerKey $ %{} 'CodeEntry
          :doc "|Keyboard key names accepted by Paint: a String or Tag, forwarded as supplied."
          :code $ quote $ defunion ListenerKey String Tag
          :examples $ []
          :schema $ quote UnionDef
        'apply-state-update $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn apply-state-update (store cursor data)
            assoc-path
              decode-map-as store $ Map Tag Dynamic
              .concat ([] :states) cursor $ [] :data
              , data
          :examples $ []
          :schema $ quote $ Fn (Map Tag Field) (List Tag) V
            -> $ Map Tag Dynamic
            :generics Field V
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |heterogeneous-state-writes)
            :code $ quote $ let
                store $ {}
                with-label $ apply-state-update store ([] :panel :label) |ready
                with-count $ apply-state-update with-label ([] :panel :count) 2
              assert= (Some |ready)
                get-in-dynamic with-count $ [] :states :panel :label :data
              assert= (Some 2)
                get-in-dynamic with-count $ [] :states :panel :count :data
        'assoc-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn assoc-path (m path value)
            let
                k $ .unwrap $ first path
                rest-path $ rest path
              if (empty? rest-path) (assoc m k value)
                let
                    child $ match (&map:get m k)
                      (:some v)
                        if (map? v)
                          decode-map-as v $ Map Tag Dynamic
                          {}
                      (:none) ({})
                  assoc m k $ assoc-path child rest-path value
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) (List Tag) V
            -> $ Map Tag Dynamic
            :generics V
            :open :decode
        'circle $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn circle (radius arg)
            let
                options $ .merge
                  {}
                    :fill-color $ [] 0 0 100 0.3
                    :line-color $ [] 0 0 100 0.8
                    :line-width 1
                  .unwrap-or arg $ {}
              {} (:type :circle)
                :position $ .unwrap-or (open-field options :position) ([] 0 0)
                :radius radius
                :fill-color $ .unwrap $ get options :fill-color
                :line-color $ .unwrap $ get options :line-color
                :line-width $ .unwrap $ get options :line-width
          :examples $ []
          :schema $ quote $ Fn Number
            Option $ Map Tag P
            -> $ Map Tag Dynamic
            :generics P
            :open :decode
        'defcomp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro defcomp (comp-name args & body)
            quasiquote $ defn ~comp-name ~args $ let
                ret $ do ~@body
                c $ quote ~comp-name
              assert (str "|component returns a map for component: " c) (map? ret)
              assert (str "|expects a :render field in function: " c)
                and (contains? ret :render)
                  fn? $
                    get ret :render
                    , .unwrap
              assert (str "|expects a :children field in map in:" c)
                and (contains? ret :children)
                  map? $
                    get ret :children
                    , .unwrap
              assert (str "|expects an :actions field in map: " c)
                and (contains? ret :actions)
                  map? $
                    get ret :actions
                    , .unwrap
              {} (:type :component)
                :name $ ~ $ to-tag (to-string comp-name)
                :children $
                  get ret :children
                  , .unwrap
                :tree $
                    get ret :render
                    , .unwrap
                  (get ret :children) .unwrap
                :actions $
                  get ret :actions
                  , .unwrap
          :examples $ []
          :schema $ quote $ Macro SyntaxSymbol SyntaxList (& Syntax)
            -> $ Definition Dynamic
        'g $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn g (props xs)
            if (list? props)
              {} (:type :group) (:position props) (:children xs)
              .merge
                decode-map-as props $ Map Tag Dynamic
                {} (:type :group) (:children xs)
          :examples $ []
          :schema $ quote $ Fn Props (List Child)
            -> $ Map Tag Dynamic
            :generics Props Child
            :open :decode
        'get-in-dynamic $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-in-dynamic (data path)
            if (empty? path) (Some data)
              let
                  k $ .unwrap $ first path
                  child-opt $ if (map? data) (&map:get data k)
                    if
                      and (list? data) (number? k)
                      if
                        and (>= k 0)
                          < k $ count data
                        Some $ &list:nth data k
                        , None
                      , None
                .and-then child-opt $ fn (child)
                  get-in-dynamic child $ rest path
          :examples $ []
          :schema $ quote $ Fn Input (List K)
            -> $ Option Dynamic
            :generics Input K
            :open :decode
        'get-shape-tree $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-shape-tree (tree)
            if (nil? tree) nil $ match (open-field tree :type)
              (:some kind)
                match kind
                  :group $ if
                    let
                        checked-pure-shape $ .unwrap-or (open-field tree :pure-shape?) false
                      if (bool? checked-pure-shape) checked-pure-shape false
                    , tree $ update
                      decode-map-as tree $ Map Tag Dynamic
                      , :children
                        fn (xs)
                          if (list? xs) (.map xs get-shape-tree) (raise "|expects group children in a list")
                  :component $ match (open-field tree :tree)
                    (:some child) (get-shape-tree child)
                    (:none) (get-shape-tree nil)
                  _ tree
              (:none)
                do (echo "|nil type from tree:" tree) nil
          :examples $ []
          :schema $ quote $ Fn Dynamic (-> Dynamic) (:features :io) (:open :reflect)
        'handle-tree-event $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-tree-event (e dispatch!)
            cond
                nil? e
                , &unit
              (map? e)
                let
                    path $ open-field e :path
                    action $ open-field e :action
                  cond
                      corokia.core/tag-equal?
                        .unwrap-or (open-field e :type) :corokia/no-event
                        , :window-resized
                      &let
                        info $ track-overcost 40 $ get-shape-tree (deref *tree-state)
                        ; with-log info
                        track-overcost 40 $ push-drawing-data! |render-canvas! info
                    (and (.some? path) (.some? action))
                      let
                          path-value $ .unwrap path
                          action-value $ .unwrap action
                          data-path $ decode-map-as
                            ->
                              decode-map-as path-value $ List Dynamic
                              .flat-map $ fn (x) ([] :children x)
                            List Dynamic
                        ; echo e
                        match
                          get-in-dynamic (deref *tree-state) data-path
                          (:none) (echo "|WARNING: cannot find target component:" data-path)
                          (:some target-component)
                            if (nil? target-component) (echo "|WARNING: cannot find target component:" data-path)
                              let
                                  actions $ decode-map-as
                                    .unwrap-or (open-field target-component :actions) ({})
                                    Map Tag Dynamic
                                  listener $ if (tag? action-value) (open-field actions action-value) (raise "|expects event action Tag")
                                match listener
                                  (:none)
                                    echo "|WARNING: cannot find comp listener" action-value |among (keys actions) "|with path" path-value
                                  (:some callback)
                                    if (fn? callback) (callback e dispatch!) (raise "|expects component event listener function")
                                ; echo target-component
                                ; echo $ deref *tree-state
                    true &unit
              true $ raise "|Expected Paint event Map or ready nil"
            , &unit
          :examples $ []
          :schema $ quote $ Fn EventInput
            Fn corokia.main/DispatchOp Dynamic (-> Unit) (:features :io :state)
            -> Unit
            :generics EventInput
            :features :io :state
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |ready-and-malformed-host-events)
              :code $ quote $ let
                  dispatch! $ fn (cursor data) (raise |unexpected-dispatch)
                assert= &unit $ handle-tree-event (host-nil) dispatch!
                assert= &unit $ handle-tree-event ({}) dispatch!
                let
                    tree @*tree-state
                  reset! *tree-state $ {} $ :children ({})
                  let
                      result $ handle-tree-event
                        {}
                          :path $ [] :missing
                          :action :click
                        , dispatch!
                    reset! *tree-state tree
                    assert= &unit result
                  let
                      result $ do
                        reset! *tree-state $ {} $ :children
                          {} $ :target $ {}
                            :actions $ {} $ :click
                              fn (e d!)
                                reset! *tree-state $ assoc
                                  decode-map-as @*tree-state $ Map Tag Dynamic
                                  , :test-dispatched e
                                , &unit
                        handle-tree-event
                          {}
                            :path $ [] :target
                            :action :click
                          , dispatch!
                        .unwrap $ open-field @*tree-state :test-dispatched
                    reset! *tree-state tree
                    assert=
                      {}
                        :path $ [] :target
                        :action :click
                      , result
            %{} 'TestEntry (:expect-trap "|Expected Paint event Map or ready nil") (:name |rejects-malformed-host-event)
              :code $ quote $ let
                  dispatch! $ fn (cursor data) (raise |unexpected-dispatch)
                handle-tree-event |wrong dispatch!
        'host-nil $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn host-nil () nil
          :examples $ []
          :schema $ quote $ Fn (-> Dynamic) (:open :host)
        'image $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn image (options)
            .merge
              decode-map-as options $ Map Tag Dynamic
              {} $ :type :image
          :examples $ []
          :schema $ quote $ Fn (Map Tag P)
            -> $ Map Tag Dynamic
            :generics P
            :open :decode
        'key-listener $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn key-listener (key action path arg)
            {} (:type :key-listener) (:key key) (:path path) (:action action) (:data arg)
          :examples $ []
          :schema $ quote $ Fn ListenerKey Tag (List K) (Option V)
            -> $ Map Tag Dynamic
            :generics K V
            :open :decode
        'open-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn open-field (data field)
            if (map? data)
              .and-then (&map:get data field)
                fn (v)
                  fn-type $ Fn Dynamic $ -> (Option Dynamic)
                  if (nil? v) None $ Some v
              , None
          :examples $ []
          :schema $ quote $ Fn Input Tag
            -> $ Option Dynamic
            :generics Input
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |reads-present-value)
              :code $ quote $ assert= (Some 1)
                open-field
                  {} $ :x 1
                  , :x
            %{} 'TestEntry (:name |represents-missing-as-none)
              :code $ quote $ assert= None
                open-field
                  {} $ :x 1
                  , :missing
        'ops $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn ops (options path)
            .merge
              decode-map-as options $ Map Tag Dynamic
              {} (:type :ops)
                :path $ match path
                  (:some xs) xs
                  (:none)
                    .unwrap-or (open-field options :path) ([])
          :examples $ []
          :schema $ quote $ Fn (Map Tag P)
            Option $ List Item
            -> $ Map Tag Dynamic
            :generics P Item
            :open :decode
        'polyline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn polyline (stops arg)
            assert "|expects stops in list of points" $ list? stops
            let
                options $ .unwrap-or arg $ {}
                position $ .unwrap-or (open-field options :position) ([] 0 0)
              merge
                {} (:line-width 1) (:line-join :round)
                  :line-color $ [] 0 0 100
                present-fields options
                {} (:type :polyline) (:position position) (:stops stops)
          :examples $ []
          :schema $ quote $ Fn
            List $ Tuple Number Number
            Option $ Map Tag P
            -> $ Map Tag Dynamic
            :generics P
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |preserves-option-overrides)
            :code $ quote $ let
                result $ polyline
                  [] $ [] 0 0
                  Some $ {}
                    :line-width $ host-nil
                    :visible false
                    :custom 0
              assert= (Some 1) (get result :line-width)
              assert= (Some false) (get result :visible)
              assert= (Some 0) (get result :custom)
              assert= (Some :polyline) (get result :type)
        'present-fields $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn present-fields (fields)
            &map:fold-kv fields (&map:empty fields)
              fn (acc key value)
                fn-type $ Fn (Map K V) K V $ -> (Map K V)
                if (nil? value) acc $ assoc acc key value
          :examples $ []
          :schema $ quote $ Fn (Map K V)
            -> $ Map K V
            :generics K V
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |preserves-false-and-zero)
            :code $ quote $ assert=
              {} (:b false) (:c 0) (:d |text)
              present-fields $ {}
                :a $ host-nil
                :b false
                :c 0
                :d |text
        'rect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn rect (sizes arg)
            let
                options $ .merge
                  {}
                    :fill-color $ [] 0 0 100 0.3
                    :line-color $ [] 0 0 100 0.8
                    :line-width 1
                  .unwrap-or arg $ {}
                position $ .unwrap-or (open-field options :position) ([] 0 0)
              {} (:type :rect) (:position position)
                :width $ .unwrap $ first sizes
                :height $ .unwrap $ last sizes
                :fill-color $ .unwrap $ get options :fill-color
                :line-color $ .unwrap $ get options :line-color
                :line-width $ .unwrap $ get options :line-width
          :examples $ []
          :schema $ quote $ Fn (List Number)
            Option $ Map Tag P
            -> $ Map Tag Dynamic
            :generics P
            :open :decode
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! (comp-tree)
            &let (tree comp-tree) (reset! *tree-state tree) (; with-log tree)
              &let
                info $ track-overcost 40 $ get-shape-tree tree
                ; with-log info
                push-drawing-data! |reset-canvas! $ [] 200 80 30
                track-overcost 40 $ push-drawing-data! |render-canvas! info
          :examples $ []
          :schema $ quote $ Fn Tree (-> Unit) (:generics Tree) (:features :io :state) (:open :reflect)
        'tag-equal? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn tag-equal? (value expected)
            if (tag? value)
              = (decode-map-as value 'Tag) expected
              , false
          :examples $ []
          :schema $ quote $ Fn T Tag (-> Bool) (:generics T) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |matches-only-tag-values)
            :code $ quote $ do
              assert= true $ tag-equal? :mouse-down :mouse-down
              assert= false $ tag-equal? :mouse-up :mouse-down
              assert= false $ tag-equal? |mouse-down :mouse-down
              assert= false $ tag-equal? (host-nil) :mouse-down
            :tags $ #{} :unit
        'text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn text (content arg)
            &let
              options $ .unwrap-or arg $ {}
              .merge options $ {} (:type :text) (:text content)
                :color $ .unwrap-or (open-field options :color) ([] 0 0 100)
                :align $ .unwrap-or (open-field options :align) :center
                :size $ .unwrap-or (open-field options :size) 14
          :examples $ []
          :schema $ quote $ Fn String
            Option $ Map Tag P
            -> $ Map Tag Dynamic
            :generics P
            :open :decode
        'touch-area $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn touch-area (action path arg)
            let
                options $ .unwrap-or arg $ {}
              .merge
                {} (:type :touch-area) (:action action) (:path path)
                , options
          :examples $ []
          :schema $ quote $ Fn Tag (List K)
            Option $ Map Tag P
            -> $ Map Tag Dynamic
            :generics K P
            :open :decode
        'update-states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-states (store op-data)
            let
                cursor $ decode-map-as
                    first op-data
                    , .unwrap
                  List Tag
                data $
                  last op-data
                  , .unwrap
              apply-state-update store cursor data
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) (List V)
            -> $ Map Tag Dynamic
            :generics V
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns corokia.core
          :require
            corokia.util :refer $ track-overcost
            calcit-paint.core :refer $ push-drawing-data!
    'corokia.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *store
            {} $ :states $ {}
              :cursor $ []
          :examples $ []
          :schema $ quote $ Ref (Map Tag Dynamic) (:open :reflect)
        'DispatchOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion DispatchOp Tag (List Tag)
          :examples $ []
          :schema $ quote UnionDef
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op data)
            match op
              (List cursor)
                do (swap! *store corokia.core/apply-state-update cursor data) &unit
              (Tag action)
                do (swap! *store updater action data) &unit
          :examples $ []
          :schema $ quote $ Fn DispatchOp Dynamic (-> Unit) (:features :state) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |typed-and-legacy-state-path)
            :code $ quote $ let
                original @*store
                cursor $ [] :panel :detail
                value $ {} (:open? false) (:count 0)
              dispatch! cursor value
              let
                  direct @*store
                reset! *store original
                dispatch! :states $ [] cursor value
                let
                    legacy @*store
                  reset! *store original
                  assert= direct legacy
                  assert= (Some value)
                    corokia.core/get-in-dynamic direct $ [] :states :panel :detail :data
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (render-page) (echo "|app started.")
            launch-canvas! $ fn (event)
              fn-type $ Fn Dynamic (-> Unit) (:features :io :state) (:open :host)
              handle-tree-event event $ fn (op data) (dispatch! op data) (render-page)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'on-error $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-error (message)
            calcit-paint.core/push-drawing-data! |render-canvas! $ {} (:type :text) (:text message)
              :position $ [] 20 40
              :align :left
              :size 16
              :color $ [] 0 80 60
          :examples $ []
          :schema $ quote $ Fn String (-> Unit)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (corokia.comp.container/clear-memo-cache!) (println |reloaded) (render-page)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-page $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-page ()
            render-app! $ comp-container $ deref *store
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state) (:open :reflect)
        'updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op data)
            match op
              :states $ if (list? data) (update-states store data) (raise "|expects state update in a list")
              _ store
          :examples $ []
          :schema $ quote $ Fn (Map Tag Dynamic) Tag Dynamic
            -> $ Map Tag Dynamic
            :open :decode
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns corokia.main
          :require
            corokia.core :refer $ render-app! >> handle-tree-event update-states
            corokia.comp.container :refer $ comp-container
            calcit-paint.core :refer $ launch-canvas!
    'corokia.util $ %{} 'FileEntry
      :defs $ {}
        'threshold-number? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn threshold-number? (value) (number? value)
          :examples $ []
          :schema $ quote $ Fn Input (-> Bool) (:generics Input) (:open :decode)
        'track-overcost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro track-overcost (threshold expr)
            let
                started $ gensym |started
                result $ gensym |result
                cost $ gensym |cost
              assert "|expects number for threshold" $ threshold-number? threshold
              quasiquote $ let
                  ~started $ monotonic-time-ms
                  ~result ~expr
                  ~cost $ &- (monotonic-time-ms) ~started
                if (&> ~cost ~threshold)
                  echo "|[corokia time]" (quote ~expr) |=> (&number:format ~cost 3) |ms
                , ~result
          :examples $ []
          :schema $ quote $ Macro (Expr Number) (Expr Dynamic)
            -> $ Expr Dynamic
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns corokia.util
