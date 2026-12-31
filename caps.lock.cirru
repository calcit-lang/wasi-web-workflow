
{} (:schema-version |1)
  :modules $ {}
    |Respo/respo-router.calcit $ {} (:commit |9e2fb5d77f14a53e16d692b252623e1c62793690)
      :ref-kind :tag
      :reference |0.13.2
      :repository |Respo/respo-router.calcit
      :dependencies $ {} (|Respo/respo.calcit |0.24.0)
        |calcit-lang/js-ffi |0.2.59
    |Respo/respo-ui.calcit $ {} (:commit |90beee563e4846496c83730d7b54f24c786c60cd)
      :ref-kind :tag
      :reference |0.21.0
      :repository |Respo/respo-ui.calcit
      :dependencies $ {} (|Respo/respo-router.calcit |0.13.2)
        |Respo/respo.calcit |0.24.0
        |calcit-lang/js-ffi |0.2.59
    |Respo/respo.calcit $ {} (:commit |1c9f628c36e3462f3bff8544e7efe2cd8d8cb690)
      :ref-kind :tag
      :reference |0.24.0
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
