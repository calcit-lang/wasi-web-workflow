
{} (:schema-version |1)
  :modules $ {}
    |Respo/respo-router.calcit $ {} (:commit |a3eba262b2710e5bfb54c9277950010fd5768478)
      :ref-kind :tag
      :reference |0.12.42
      :repository |Respo/respo-router.calcit
      :dependencies $ {} (|Respo/respo.calcit |0.21.0)
        |calcit-lang/js-ffi |0.2.55
    |Respo/respo-ui.calcit $ {} (:commit |9bdcae77f52388f1728899ca268139cfc8977ec4)
      :ref-kind :tag
      :reference |0.17.1
      :repository |Respo/respo-ui.calcit
      :dependencies $ {} (|Respo/respo-router.calcit |0.12.42)
        |Respo/respo.calcit |0.21.2
        |calcit-lang/js-ffi |0.2.55
    |Respo/respo.calcit $ {} (:commit |c1419f2d375890a7491c3bd191cb20eb16243fcf)
      :ref-kind :tag
      :reference |0.21.2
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
    |calcit-lang/js-ffi $ {} (:commit |7110f127b8963db5b91c31ff7cf9e1e96ef5dcc8)
      :ref-kind :tag
      :reference |0.2.58
      :repository |calcit-lang/js-ffi
      :dependencies $ {}
    |calcit-lang/unionid.calcit $ {} (:commit |3e848b84df723f133160f1057ade2bfce258c9ea)
      :ref-kind :tag
      :reference |0.5.0
      :repository |calcit-lang/unionid.calcit
      :dependencies $ {}
