
{} (:schema-version |1)
  :modules $ {}
    |Respo/respo-router.calcit $ {} (:commit |be5fc34346ea3db94aeabef4ae06d66d846cd811)
      :ref-kind :tag
      :reference |0.13.0
      :repository |Respo/respo-router.calcit
      :dependencies $ {} (|Respo/respo.calcit |0.22.0)
        |calcit-lang/js-ffi |0.2.59
    |Respo/respo-ui.calcit $ {} (:commit |c26cf2090314f22f426ed8f44868897e6939d34a)
      :ref-kind :tag
      :reference |0.19.0
      :repository |Respo/respo-ui.calcit
      :dependencies $ {} (|Respo/respo-router.calcit |0.13.0)
        |Respo/respo.calcit |0.22.1
        |calcit-lang/js-ffi |0.2.59
    |Respo/respo.calcit $ {} (:commit |55c546747fee725d47649bf66fbb28f57d12da22)
      :ref-kind :tag
      :reference |0.22.1
      :repository |Respo/respo.calcit
      :dependencies $ {} $ |calcit-lang/js-ffi |0.2.59
    |calcit-lang/calcit.std $ {} (:commit |c35f7431edea90e2117a65b528349dda36665150)
      :ref-kind :tag
      :reference |0.8.0
      :repository |calcit-lang/calcit.std
      :dependencies $ {}
    |calcit-lang/calcit.web $ {} (:commit |603f5eb7b9df620b6026149b17450cd667295eff)
      :ref-kind :tag
      :reference |0.2.0
      :repository |calcit-lang/calcit.web
      :dependencies $ {} $ |calcit-lang/calcit.std |0.8.0
    |calcit-lang/js-ffi $ {} (:commit |b51b44bbd8c320181953c46af0f351b81ff14390)
      :ref-kind :tag
      :reference |0.2.59
      :repository |calcit-lang/js-ffi
      :dependencies $ {}
    |calcit-lang/unionid.calcit $ {} (:commit |3e848b84df723f133160f1057ade2bfce258c9ea)
      :ref-kind :tag
      :reference |0.5.0
      :repository |calcit-lang/unionid.calcit
      :dependencies $ {}
