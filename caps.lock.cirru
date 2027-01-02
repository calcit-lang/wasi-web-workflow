
{} (:schema-version |1)
  :modules $ {}
    |Respo/respo-router.calcit $ {} (:commit |4a8189edbe86e8c595abadf892d3c29c05d86e48)
      :ref-kind :tag
      :reference |0.13.5
      :repository |Respo/respo-router.calcit
      :dependencies $ {} (|Respo/respo.calcit |0.25.2)
        |calcit-lang/js-ffi |0.2.59
    |Respo/respo-ui.calcit $ {} (:commit |a497c2dd79546ab00edc4a7f6bda2e8f20509c4a)
      :ref-kind :tag
      :reference |0.24.2
      :repository |Respo/respo-ui.calcit
      :dependencies $ {} (|Respo/respo-router.calcit |0.13.5)
        |Respo/respo.calcit |0.25.2
        |calcit-lang/js-ffi |0.2.59
    |Respo/respo.calcit $ {} (:commit |6d05ef49159124712d258449cbcc00230da686ae)
      :ref-kind :tag
      :reference |0.25.2
      :repository |Respo/respo.calcit
      :dependencies $ {} $ |calcit-lang/js-ffi |0.2.59
    |calcit-lang/calcit.std $ {} (:commit |ce2e264e89f77f3488ce94ff65f317e24b5d5db8)
      :ref-kind :tag
      :reference |0.10.1
      :repository |calcit-lang/calcit.std
      :dependencies $ {}
    |calcit-lang/calcit.web $ {} (:commit |ef83fd4feedd2a7b84bfe09f0cb88eca554995c5)
      :ref-kind :tag
      :reference |0.6.1
      :repository |calcit-lang/calcit.web
      :dependencies $ {} $ |calcit-lang/calcit.std |0.10.1
    |calcit-lang/js-ffi $ {} (:commit |b51b44bbd8c320181953c46af0f351b81ff14390)
      :ref-kind :tag
      :reference |0.2.59
      :repository |calcit-lang/js-ffi
      :dependencies $ {}
    |calcit-lang/unionid.calcit $ {} (:commit |d94a85ac7d1269aac39b803b234202fa473c8b6d)
      :ref-kind :tag
      :reference |0.5.1
      :repository |calcit-lang/unionid.calcit
      :dependencies $ {}
