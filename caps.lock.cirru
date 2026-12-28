
{} (:schema-version |1)
  :modules $ {}
    |Respo/respo-router.calcit $ {} (:commit |a3eba262b2710e5bfb54c9277950010fd5768478)
      :ref-kind :tag
      :reference |0.12.42
      :repository |Respo/respo-router.calcit
      :dependencies $ {} (|Respo/respo.calcit |0.21.0)
        |calcit-lang/js-ffi |0.2.55
    |Respo/respo-ui.calcit $ {} (:commit |2503dabb7ae63f1a5993b1ef023c4d0333b5d02f)
      :ref-kind :tag
      :reference |0.17.0
      :repository |Respo/respo-ui.calcit
      :dependencies $ {} (|Respo/respo-router.calcit |0.12.42)
        |Respo/respo.calcit |0.21.0
        |calcit-lang/js-ffi |0.2.55
    |Respo/respo.calcit $ {} (:commit |ff99569f75200ab1ff8450e06a6d220c75a3b417)
      :ref-kind :tag
      :reference |0.21.1
      :repository |Respo/respo.calcit
      :dependencies $ {} $ |calcit-lang/js-ffi |0.2.55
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
    |calcit-lang/js-ffi $ {} (:commit |677bd7730cacf26e46af310e828405393c51a223)
      :ref-kind :tag
      :reference |0.2.57
      :repository |calcit-lang/js-ffi
      :dependencies $ {}
    |calcit-lang/unionid.calcit $ {} (:commit |3e848b84df723f133160f1057ade2bfce258c9ea)
      :ref-kind :tag
      :reference |0.5.0
      :repository |calcit-lang/unionid.calcit
      :dependencies $ {}
