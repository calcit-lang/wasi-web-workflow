
{} (:schema-version |1)
  :modules $ {}
    |Respo/respo-router.calcit $ {} (:commit |ba4cff09e36cdff741d0212773ff2f58c688253a)
      :ref-kind :tag
      :reference |0.12.40
      :repository |Respo/respo-router.calcit
      :dependencies $ {} (|Respo/respo.calcit |0.20.24)
        |calcit-lang/js-ffi |0.2.54
    |Respo/respo-ui.calcit $ {} (:commit |9ea0af5da3f8dea8b966670681721a2157b18c59)
      :ref-kind :tag
      :reference |0.16.26
      :repository |Respo/respo-ui.calcit
      :dependencies $ {} (|Respo/respo-router.calcit |0.12.40)
        |Respo/respo.calcit |0.20.24
        |calcit-lang/js-ffi |0.2.54
    |Respo/respo.calcit $ {} (:commit |a691dbbabef3d41dad09694b1be0f0ed0fc9207e)
      :ref-kind :tag
      :reference |0.20.25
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
    |calcit-lang/js-ffi $ {} (:commit |1923a2f853579ddaeb87caa48cbf71a2c8406b3f)
      :ref-kind :tag
      :reference |0.2.55
      :repository |calcit-lang/js-ffi
      :dependencies $ {}
    |calcit-lang/unionid.calcit $ {} (:commit |be695aedebb0881a4becdfa6ec3d976066263091)
      :ref-kind :tag
      :reference |0.1.0
      :repository |calcit-lang/unionid.calcit
      :dependencies $ {}
