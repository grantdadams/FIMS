# `get_estimates()` works with deterministic run

    Code
      estimates_snapshot <- dplyr::select(FIMS:::estimates_big_unoptimized,
      -estimated, -expected, -uncertainty, -gradient, -likelihood, -log_like_cv)
      estimates_snapshot_lines <- capture.output(print(estimates_snapshot, n = 320,
        width = Inf))
      cat(trimws(estimates_snapshot_lines, which = "right"), sep = "\n")
    Output
      # A tibble: 13,967 x 19
          module_name module_id module_type  label            type   type_id
          <chr>           <int> <chr>        <chr>            <chr>    <int>
        1 Selectivity         1 Logistic     inflection_point vector      NA
        2 Selectivity         1 Logistic     slope            vector      NA
        3 Selectivity         2 Logistic     inflection_point vector      NA
        4 Selectivity         2 Logistic     slope            vector      NA
        5 Fleet               1 <NA>         log_q            vector      NA
        6 Fleet               1 <NA>         log_Fmort        vector      NA
        7 Fleet               1 <NA>         log_Fmort        vector      NA
        8 Fleet               1 <NA>         log_Fmort        vector      NA
        9 Fleet               1 <NA>         log_Fmort        vector      NA
       10 Fleet               1 <NA>         log_Fmort        vector      NA
       11 Fleet               1 <NA>         log_Fmort        vector      NA
       12 Fleet               1 <NA>         log_Fmort        vector      NA
       13 Fleet               1 <NA>         log_Fmort        vector      NA
       14 Fleet               1 <NA>         log_Fmort        vector      NA
       15 Fleet               1 <NA>         log_Fmort        vector      NA
       16 Fleet               1 <NA>         log_Fmort        vector      NA
       17 Fleet               1 <NA>         log_Fmort        vector      NA
       18 Fleet               1 <NA>         log_Fmort        vector      NA
       19 Fleet               1 <NA>         log_Fmort        vector      NA
       20 Fleet               1 <NA>         log_Fmort        vector      NA
       21 Fleet               1 <NA>         log_Fmort        vector      NA
       22 Fleet               1 <NA>         log_Fmort        vector      NA
       23 Fleet               1 <NA>         log_Fmort        vector      NA
       24 Fleet               1 <NA>         log_Fmort        vector      NA
       25 Fleet               1 <NA>         log_Fmort        vector      NA
       26 Fleet               1 <NA>         log_Fmort        vector      NA
       27 Fleet               1 <NA>         log_Fmort        vector      NA
       28 Fleet               1 <NA>         log_Fmort        vector      NA
       29 Fleet               1 <NA>         log_Fmort        vector      NA
       30 Fleet               1 <NA>         log_Fmort        vector      NA
       31 Fleet               1 <NA>         log_Fmort        vector      NA
       32 Fleet               1 <NA>         log_Fmort        vector      NA
       33 Fleet               1 <NA>         log_Fmort        vector      NA
       34 Fleet               1 <NA>         log_Fmort        vector      NA
       35 Fleet               1 <NA>         log_Fmort        vector      NA
       36 Fleet               2 <NA>         log_q            vector      NA
       37 Fleet               2 <NA>         log_Fmort        vector      NA
       38 Fleet               2 <NA>         log_Fmort        vector      NA
       39 Fleet               2 <NA>         log_Fmort        vector      NA
       40 Fleet               2 <NA>         log_Fmort        vector      NA
       41 Fleet               2 <NA>         log_Fmort        vector      NA
       42 Fleet               2 <NA>         log_Fmort        vector      NA
       43 Fleet               2 <NA>         log_Fmort        vector      NA
       44 Fleet               2 <NA>         log_Fmort        vector      NA
       45 Fleet               2 <NA>         log_Fmort        vector      NA
       46 Fleet               2 <NA>         log_Fmort        vector      NA
       47 Fleet               2 <NA>         log_Fmort        vector      NA
       48 Fleet               2 <NA>         log_Fmort        vector      NA
       49 Fleet               2 <NA>         log_Fmort        vector      NA
       50 Fleet               2 <NA>         log_Fmort        vector      NA
       51 Fleet               2 <NA>         log_Fmort        vector      NA
       52 Fleet               2 <NA>         log_Fmort        vector      NA
       53 Fleet               2 <NA>         log_Fmort        vector      NA
       54 Fleet               2 <NA>         log_Fmort        vector      NA
       55 Fleet               2 <NA>         log_Fmort        vector      NA
       56 Fleet               2 <NA>         log_Fmort        vector      NA
       57 Fleet               2 <NA>         log_Fmort        vector      NA
       58 Fleet               2 <NA>         log_Fmort        vector      NA
       59 Fleet               2 <NA>         log_Fmort        vector      NA
       60 Fleet               2 <NA>         log_Fmort        vector      NA
       61 Fleet               2 <NA>         log_Fmort        vector      NA
       62 Fleet               2 <NA>         log_Fmort        vector      NA
       63 Fleet               2 <NA>         log_Fmort        vector      NA
       64 Fleet               2 <NA>         log_Fmort        vector      NA
       65 Fleet               2 <NA>         log_Fmort        vector      NA
       66 Fleet               2 <NA>         log_Fmort        vector      NA
       67 Recruitment         1 BevertonHolt log_rzero        vector      NA
       68 Recruitment         1 BevertonHolt logit_steep      vector      NA
       69 Recruitment         1 BevertonHolt log_devs         vector      NA
       70 Recruitment         1 BevertonHolt log_devs         vector      NA
       71 Recruitment         1 BevertonHolt log_devs         vector      NA
       72 Recruitment         1 BevertonHolt log_devs         vector      NA
       73 Recruitment         1 BevertonHolt log_devs         vector      NA
       74 Recruitment         1 BevertonHolt log_devs         vector      NA
       75 Recruitment         1 BevertonHolt log_devs         vector      NA
       76 Recruitment         1 BevertonHolt log_devs         vector      NA
       77 Recruitment         1 BevertonHolt log_devs         vector      NA
       78 Recruitment         1 BevertonHolt log_devs         vector      NA
       79 Recruitment         1 BevertonHolt log_devs         vector      NA
       80 Recruitment         1 BevertonHolt log_devs         vector      NA
       81 Recruitment         1 BevertonHolt log_devs         vector      NA
       82 Recruitment         1 BevertonHolt log_devs         vector      NA
       83 Recruitment         1 BevertonHolt log_devs         vector      NA
       84 Recruitment         1 BevertonHolt log_devs         vector      NA
       85 Recruitment         1 BevertonHolt log_devs         vector      NA
       86 Recruitment         1 BevertonHolt log_devs         vector      NA
       87 Recruitment         1 BevertonHolt log_devs         vector      NA
       88 Recruitment         1 BevertonHolt log_devs         vector      NA
       89 Recruitment         1 BevertonHolt log_devs         vector      NA
       90 Recruitment         1 BevertonHolt log_devs         vector      NA
       91 Recruitment         1 BevertonHolt log_devs         vector      NA
       92 Recruitment         1 BevertonHolt log_devs         vector      NA
       93 Recruitment         1 BevertonHolt log_devs         vector      NA
       94 Recruitment         1 BevertonHolt log_devs         vector      NA
       95 Recruitment         1 BevertonHolt log_devs         vector      NA
       96 Recruitment         1 BevertonHolt log_devs         vector      NA
       97 Recruitment         1 BevertonHolt log_devs         vector      NA
       98 Recruitment         1 BevertonHolt log_sd           vector      NA
       99 Maturity            1 Logistic     inflection_point vector      NA
      100 Maturity            1 Logistic     slope            vector      NA
      101 Population         NA <NA>         log_M            vector      NA
      102 Population         NA <NA>         log_M            vector      NA
      103 Population         NA <NA>         log_M            vector      NA
      104 Population         NA <NA>         log_M            vector      NA
      105 Population         NA <NA>         log_M            vector      NA
      106 Population         NA <NA>         log_M            vector      NA
      107 Population         NA <NA>         log_M            vector      NA
      108 Population         NA <NA>         log_M            vector      NA
      109 Population         NA <NA>         log_M            vector      NA
      110 Population         NA <NA>         log_M            vector      NA
      111 Population         NA <NA>         log_M            vector      NA
      112 Population         NA <NA>         log_M            vector      NA
      113 Population         NA <NA>         log_M            vector      NA
      114 Population         NA <NA>         log_M            vector      NA
      115 Population         NA <NA>         log_M            vector      NA
      116 Population         NA <NA>         log_M            vector      NA
      117 Population         NA <NA>         log_M            vector      NA
      118 Population         NA <NA>         log_M            vector      NA
      119 Population         NA <NA>         log_M            vector      NA
      120 Population         NA <NA>         log_M            vector      NA
      121 Population         NA <NA>         log_M            vector      NA
      122 Population         NA <NA>         log_M            vector      NA
      123 Population         NA <NA>         log_M            vector      NA
      124 Population         NA <NA>         log_M            vector      NA
      125 Population         NA <NA>         log_M            vector      NA
      126 Population         NA <NA>         log_M            vector      NA
      127 Population         NA <NA>         log_M            vector      NA
      128 Population         NA <NA>         log_M            vector      NA
      129 Population         NA <NA>         log_M            vector      NA
      130 Population         NA <NA>         log_M            vector      NA
      131 Population         NA <NA>         log_M            vector      NA
      132 Population         NA <NA>         log_M            vector      NA
      133 Population         NA <NA>         log_M            vector      NA
      134 Population         NA <NA>         log_M            vector      NA
      135 Population         NA <NA>         log_M            vector      NA
      136 Population         NA <NA>         log_M            vector      NA
      137 Population         NA <NA>         log_M            vector      NA
      138 Population         NA <NA>         log_M            vector      NA
      139 Population         NA <NA>         log_M            vector      NA
      140 Population         NA <NA>         log_M            vector      NA
      141 Population         NA <NA>         log_M            vector      NA
      142 Population         NA <NA>         log_M            vector      NA
      143 Population         NA <NA>         log_M            vector      NA
      144 Population         NA <NA>         log_M            vector      NA
      145 Population         NA <NA>         log_M            vector      NA
      146 Population         NA <NA>         log_M            vector      NA
      147 Population         NA <NA>         log_M            vector      NA
      148 Population         NA <NA>         log_M            vector      NA
      149 Population         NA <NA>         log_M            vector      NA
      150 Population         NA <NA>         log_M            vector      NA
      151 Population         NA <NA>         log_M            vector      NA
      152 Population         NA <NA>         log_M            vector      NA
      153 Population         NA <NA>         log_M            vector      NA
      154 Population         NA <NA>         log_M            vector      NA
      155 Population         NA <NA>         log_M            vector      NA
      156 Population         NA <NA>         log_M            vector      NA
      157 Population         NA <NA>         log_M            vector      NA
      158 Population         NA <NA>         log_M            vector      NA
      159 Population         NA <NA>         log_M            vector      NA
      160 Population         NA <NA>         log_M            vector      NA
      161 Population         NA <NA>         log_M            vector      NA
      162 Population         NA <NA>         log_M            vector      NA
      163 Population         NA <NA>         log_M            vector      NA
      164 Population         NA <NA>         log_M            vector      NA
      165 Population         NA <NA>         log_M            vector      NA
      166 Population         NA <NA>         log_M            vector      NA
      167 Population         NA <NA>         log_M            vector      NA
      168 Population         NA <NA>         log_M            vector      NA
      169 Population         NA <NA>         log_M            vector      NA
      170 Population         NA <NA>         log_M            vector      NA
      171 Population         NA <NA>         log_M            vector      NA
      172 Population         NA <NA>         log_M            vector      NA
      173 Population         NA <NA>         log_M            vector      NA
      174 Population         NA <NA>         log_M            vector      NA
      175 Population         NA <NA>         log_M            vector      NA
      176 Population         NA <NA>         log_M            vector      NA
      177 Population         NA <NA>         log_M            vector      NA
      178 Population         NA <NA>         log_M            vector      NA
      179 Population         NA <NA>         log_M            vector      NA
      180 Population         NA <NA>         log_M            vector      NA
      181 Population         NA <NA>         log_M            vector      NA
      182 Population         NA <NA>         log_M            vector      NA
      183 Population         NA <NA>         log_M            vector      NA
      184 Population         NA <NA>         log_M            vector      NA
      185 Population         NA <NA>         log_M            vector      NA
      186 Population         NA <NA>         log_M            vector      NA
      187 Population         NA <NA>         log_M            vector      NA
      188 Population         NA <NA>         log_M            vector      NA
      189 Population         NA <NA>         log_M            vector      NA
      190 Population         NA <NA>         log_M            vector      NA
      191 Population         NA <NA>         log_M            vector      NA
      192 Population         NA <NA>         log_M            vector      NA
      193 Population         NA <NA>         log_M            vector      NA
      194 Population         NA <NA>         log_M            vector      NA
      195 Population         NA <NA>         log_M            vector      NA
      196 Population         NA <NA>         log_M            vector      NA
      197 Population         NA <NA>         log_M            vector      NA
      198 Population         NA <NA>         log_M            vector      NA
      199 Population         NA <NA>         log_M            vector      NA
      200 Population         NA <NA>         log_M            vector      NA
      201 Population         NA <NA>         log_M            vector      NA
      202 Population         NA <NA>         log_M            vector      NA
      203 Population         NA <NA>         log_M            vector      NA
      204 Population         NA <NA>         log_M            vector      NA
      205 Population         NA <NA>         log_M            vector      NA
      206 Population         NA <NA>         log_M            vector      NA
      207 Population         NA <NA>         log_M            vector      NA
      208 Population         NA <NA>         log_M            vector      NA
      209 Population         NA <NA>         log_M            vector      NA
      210 Population         NA <NA>         log_M            vector      NA
      211 Population         NA <NA>         log_M            vector      NA
      212 Population         NA <NA>         log_M            vector      NA
      213 Population         NA <NA>         log_M            vector      NA
      214 Population         NA <NA>         log_M            vector      NA
      215 Population         NA <NA>         log_M            vector      NA
      216 Population         NA <NA>         log_M            vector      NA
      217 Population         NA <NA>         log_M            vector      NA
      218 Population         NA <NA>         log_M            vector      NA
      219 Population         NA <NA>         log_M            vector      NA
      220 Population         NA <NA>         log_M            vector      NA
      221 Population         NA <NA>         log_M            vector      NA
      222 Population         NA <NA>         log_M            vector      NA
      223 Population         NA <NA>         log_M            vector      NA
      224 Population         NA <NA>         log_M            vector      NA
      225 Population         NA <NA>         log_M            vector      NA
      226 Population         NA <NA>         log_M            vector      NA
      227 Population         NA <NA>         log_M            vector      NA
      228 Population         NA <NA>         log_M            vector      NA
      229 Population         NA <NA>         log_M            vector      NA
      230 Population         NA <NA>         log_M            vector      NA
      231 Population         NA <NA>         log_M            vector      NA
      232 Population         NA <NA>         log_M            vector      NA
      233 Population         NA <NA>         log_M            vector      NA
      234 Population         NA <NA>         log_M            vector      NA
      235 Population         NA <NA>         log_M            vector      NA
      236 Population         NA <NA>         log_M            vector      NA
      237 Population         NA <NA>         log_M            vector      NA
      238 Population         NA <NA>         log_M            vector      NA
      239 Population         NA <NA>         log_M            vector      NA
      240 Population         NA <NA>         log_M            vector      NA
      241 Population         NA <NA>         log_M            vector      NA
      242 Population         NA <NA>         log_M            vector      NA
      243 Population         NA <NA>         log_M            vector      NA
      244 Population         NA <NA>         log_M            vector      NA
      245 Population         NA <NA>         log_M            vector      NA
      246 Population         NA <NA>         log_M            vector      NA
      247 Population         NA <NA>         log_M            vector      NA
      248 Population         NA <NA>         log_M            vector      NA
      249 Population         NA <NA>         log_M            vector      NA
      250 Population         NA <NA>         log_M            vector      NA
      251 Population         NA <NA>         log_M            vector      NA
      252 Population         NA <NA>         log_M            vector      NA
      253 Population         NA <NA>         log_M            vector      NA
      254 Population         NA <NA>         log_M            vector      NA
      255 Population         NA <NA>         log_M            vector      NA
      256 Population         NA <NA>         log_M            vector      NA
      257 Population         NA <NA>         log_M            vector      NA
      258 Population         NA <NA>         log_M            vector      NA
      259 Population         NA <NA>         log_M            vector      NA
      260 Population         NA <NA>         log_M            vector      NA
      261 Population         NA <NA>         log_M            vector      NA
      262 Population         NA <NA>         log_M            vector      NA
      263 Population         NA <NA>         log_M            vector      NA
      264 Population         NA <NA>         log_M            vector      NA
      265 Population         NA <NA>         log_M            vector      NA
      266 Population         NA <NA>         log_M            vector      NA
      267 Population         NA <NA>         log_M            vector      NA
      268 Population         NA <NA>         log_M            vector      NA
      269 Population         NA <NA>         log_M            vector      NA
      270 Population         NA <NA>         log_M            vector      NA
      271 Population         NA <NA>         log_M            vector      NA
      272 Population         NA <NA>         log_M            vector      NA
      273 Population         NA <NA>         log_M            vector      NA
      274 Population         NA <NA>         log_M            vector      NA
      275 Population         NA <NA>         log_M            vector      NA
      276 Population         NA <NA>         log_M            vector      NA
      277 Population         NA <NA>         log_M            vector      NA
      278 Population         NA <NA>         log_M            vector      NA
      279 Population         NA <NA>         log_M            vector      NA
      280 Population         NA <NA>         log_M            vector      NA
      281 Population         NA <NA>         log_M            vector      NA
      282 Population         NA <NA>         log_M            vector      NA
      283 Population         NA <NA>         log_M            vector      NA
      284 Population         NA <NA>         log_M            vector      NA
      285 Population         NA <NA>         log_M            vector      NA
      286 Population         NA <NA>         log_M            vector      NA
      287 Population         NA <NA>         log_M            vector      NA
      288 Population         NA <NA>         log_M            vector      NA
      289 Population         NA <NA>         log_M            vector      NA
      290 Population         NA <NA>         log_M            vector      NA
      291 Population         NA <NA>         log_M            vector      NA
      292 Population         NA <NA>         log_M            vector      NA
      293 Population         NA <NA>         log_M            vector      NA
      294 Population         NA <NA>         log_M            vector      NA
      295 Population         NA <NA>         log_M            vector      NA
      296 Population         NA <NA>         log_M            vector      NA
      297 Population         NA <NA>         log_M            vector      NA
      298 Population         NA <NA>         log_M            vector      NA
      299 Population         NA <NA>         log_M            vector      NA
      300 Population         NA <NA>         log_M            vector      NA
      301 Population         NA <NA>         log_M            vector      NA
      302 Population         NA <NA>         log_M            vector      NA
      303 Population         NA <NA>         log_M            vector      NA
      304 Population         NA <NA>         log_M            vector      NA
      305 Population         NA <NA>         log_M            vector      NA
      306 Population         NA <NA>         log_M            vector      NA
      307 Population         NA <NA>         log_M            vector      NA
      308 Population         NA <NA>         log_M            vector      NA
      309 Population         NA <NA>         log_M            vector      NA
      310 Population         NA <NA>         log_M            vector      NA
      311 Population         NA <NA>         log_M            vector      NA
      312 Population         NA <NA>         log_M            vector      NA
      313 Population         NA <NA>         log_M            vector      NA
      314 Population         NA <NA>         log_M            vector      NA
      315 Population         NA <NA>         log_M            vector      NA
      316 Population         NA <NA>         log_M            vector      NA
      317 Population         NA <NA>         log_M            vector      NA
      318 Population         NA <NA>         log_M            vector      NA
      319 Population         NA <NA>         log_M            vector      NA
      320 Population         NA <NA>         log_M            vector      NA
          parameter_id fleet   sex    year   age length     input observed
                 <int> <chr>   <chr> <int> <dbl>  <dbl>     <dbl>    <dbl>
        1            1 fleet1  <NA>     NA    NA     NA    2            NA
        2            2 fleet1  <NA>     NA    NA     NA    1            NA
        3            3 survey1 <NA>     NA    NA     NA    1.5          NA
        4            4 survey1 <NA>     NA    NA     NA    2            NA
        5            5 fleet1  <NA>     NA    NA     NA    0            NA
        6            6 fleet1  <NA>      1    NA     NA   -4.66         NA
        7            7 fleet1  <NA>      2    NA     NA   -3.60         NA
        8            8 fleet1  <NA>      3    NA     NA   -3.10         NA
        9            9 fleet1  <NA>      4    NA     NA   -2.80         NA
       10           10 fleet1  <NA>      5    NA     NA   -3.02         NA
       11           11 fleet1  <NA>      6    NA     NA   -2.44         NA
       12           12 fleet1  <NA>      7    NA     NA   -2.43         NA
       13           13 fleet1  <NA>      8    NA     NA   -1.68         NA
       14           14 fleet1  <NA>      9    NA     NA   -2.22         NA
       15           15 fleet1  <NA>     10    NA     NA   -2.02         NA
       16           16 fleet1  <NA>     11    NA     NA   -1.89         NA
       17           17 fleet1  <NA>     12    NA     NA   -1.82         NA
       18           18 fleet1  <NA>     13    NA     NA   -2.15         NA
       19           19 fleet1  <NA>     14    NA     NA   -1.78         NA
       20           20 fleet1  <NA>     15    NA     NA   -1.71         NA
       21           21 fleet1  <NA>     16    NA     NA   -1.82         NA
       22           22 fleet1  <NA>     17    NA     NA   -1.16         NA
       23           23 fleet1  <NA>     18    NA     NA   -1.36         NA
       24           24 fleet1  <NA>     19    NA     NA   -1.37         NA
       25           25 fleet1  <NA>     20    NA     NA   -1.38         NA
       26           26 fleet1  <NA>     21    NA     NA   -1.05         NA
       27           27 fleet1  <NA>     22    NA     NA   -1.37         NA
       28           28 fleet1  <NA>     23    NA     NA   -0.871        NA
       29           29 fleet1  <NA>     24    NA     NA   -1.06         NA
       30           30 fleet1  <NA>     25    NA     NA   -1.07         NA
       31           31 fleet1  <NA>     26    NA     NA   -1.16         NA
       32           32 fleet1  <NA>     27    NA     NA   -1.18         NA
       33           33 fleet1  <NA>     28    NA     NA   -0.840        NA
       34           34 fleet1  <NA>     29    NA     NA   -1.11         NA
       35           35 fleet1  <NA>     30    NA     NA   -0.694        NA
       36           36 survey1 <NA>     NA    NA     NA  -14.9          NA
       37           37 survey1 <NA>      1    NA     NA -200            NA
       38           38 survey1 <NA>      2    NA     NA -200            NA
       39           39 survey1 <NA>      3    NA     NA -200            NA
       40           40 survey1 <NA>      4    NA     NA -200            NA
       41           41 survey1 <NA>      5    NA     NA -200            NA
       42           42 survey1 <NA>      6    NA     NA -200            NA
       43           43 survey1 <NA>      7    NA     NA -200            NA
       44           44 survey1 <NA>      8    NA     NA -200            NA
       45           45 survey1 <NA>      9    NA     NA -200            NA
       46           46 survey1 <NA>     10    NA     NA -200            NA
       47           47 survey1 <NA>     11    NA     NA -200            NA
       48           48 survey1 <NA>     12    NA     NA -200            NA
       49           49 survey1 <NA>     13    NA     NA -200            NA
       50           50 survey1 <NA>     14    NA     NA -200            NA
       51           51 survey1 <NA>     15    NA     NA -200            NA
       52           52 survey1 <NA>     16    NA     NA -200            NA
       53           53 survey1 <NA>     17    NA     NA -200            NA
       54           54 survey1 <NA>     18    NA     NA -200            NA
       55           55 survey1 <NA>     19    NA     NA -200            NA
       56           56 survey1 <NA>     20    NA     NA -200            NA
       57           57 survey1 <NA>     21    NA     NA -200            NA
       58           58 survey1 <NA>     22    NA     NA -200            NA
       59           59 survey1 <NA>     23    NA     NA -200            NA
       60           60 survey1 <NA>     24    NA     NA -200            NA
       61           61 survey1 <NA>     25    NA     NA -200            NA
       62           62 survey1 <NA>     26    NA     NA -200            NA
       63           63 survey1 <NA>     27    NA     NA -200            NA
       64           64 survey1 <NA>     28    NA     NA -200            NA
       65           65 survey1 <NA>     29    NA     NA -200            NA
       66           66 survey1 <NA>     30    NA     NA -200            NA
       67           67 <NA>    <NA>     NA    NA     NA   13.8          NA
       68           68 <NA>    <NA>     NA    NA     NA    0.788        NA
       69           69 <NA>    <NA>      2    NA     NA    0.438        NA
       70           70 <NA>    <NA>      3    NA     NA   -0.133        NA
       71           71 <NA>    <NA>      4    NA     NA   -0.433        NA
       72           72 <NA>    <NA>      5    NA     NA    0.649        NA
       73           73 <NA>    <NA>      6    NA     NA    0.506        NA
       74           74 <NA>    <NA>      7    NA     NA   -0.0696       NA
       75           75 <NA>    <NA>      8    NA     NA    0.302        NA
       76           76 <NA>    <NA>      9    NA     NA   -0.0826       NA
       77           77 <NA>    <NA>     10    NA     NA    0.207        NA
       78           78 <NA>    <NA>     11    NA     NA    0.153        NA
       79           79 <NA>    <NA>     12    NA     NA   -0.217        NA
       80           80 <NA>    <NA>     13    NA     NA   -0.133        NA
       81           81 <NA>    <NA>     14    NA     NA    0.112        NA
       82           82 <NA>    <NA>     15    NA     NA   -0.107        NA
       83           83 <NA>    <NA>     16    NA     NA    0.269        NA
       84           84 <NA>    <NA>     17    NA     NA    0.241        NA
       85           85 <NA>    <NA>     18    NA     NA   -0.545        NA
       86           86 <NA>    <NA>     19    NA     NA   -0.237        NA
       87           87 <NA>    <NA>     20    NA     NA   -0.585        NA
       88           88 <NA>    <NA>     21    NA     NA    0.301        NA
       89           89 <NA>    <NA>     22    NA     NA    0.219        NA
       90           90 <NA>    <NA>     23    NA     NA   -0.223        NA
       91           91 <NA>    <NA>     24    NA     NA   -0.514        NA
       92           92 <NA>    <NA>     25    NA     NA    0.157        NA
       93           93 <NA>    <NA>     26    NA     NA   -0.540        NA
       94           94 <NA>    <NA>     27    NA     NA   -0.196        NA
       95           95 <NA>    <NA>     28    NA     NA    0.201        NA
       96           96 <NA>    <NA>     29    NA     NA    0.372        NA
       97           97 <NA>    <NA>     30    NA     NA   -0.0716       NA
       98           98 <NA>    <NA>     NA    NA     NA   -0.916        NA
       99           99 <NA>    <NA>     NA    NA     NA    2.25         NA
      100          100 <NA>    <NA>     NA    NA     NA    3            NA
      101          101 <NA>    <NA>      1     1     NA   -1.61         NA
      102          102 <NA>    <NA>      1     2     NA   -1.61         NA
      103          103 <NA>    <NA>      1     3     NA   -1.61         NA
      104          104 <NA>    <NA>      1     4     NA   -1.61         NA
      105          105 <NA>    <NA>      1     5     NA   -1.61         NA
      106          106 <NA>    <NA>      1     6     NA   -1.61         NA
      107          107 <NA>    <NA>      1     7     NA   -1.61         NA
      108          108 <NA>    <NA>      1     8     NA   -1.61         NA
      109          109 <NA>    <NA>      1     9     NA   -1.61         NA
      110          110 <NA>    <NA>      1    10     NA   -1.61         NA
      111          111 <NA>    <NA>      1    11     NA   -1.61         NA
      112          112 <NA>    <NA>      1    12     NA   -1.61         NA
      113          113 <NA>    <NA>      2     1     NA   -1.61         NA
      114          114 <NA>    <NA>      2     2     NA   -1.61         NA
      115          115 <NA>    <NA>      2     3     NA   -1.61         NA
      116          116 <NA>    <NA>      2     4     NA   -1.61         NA
      117          117 <NA>    <NA>      2     5     NA   -1.61         NA
      118          118 <NA>    <NA>      2     6     NA   -1.61         NA
      119          119 <NA>    <NA>      2     7     NA   -1.61         NA
      120          120 <NA>    <NA>      2     8     NA   -1.61         NA
      121          121 <NA>    <NA>      2     9     NA   -1.61         NA
      122          122 <NA>    <NA>      2    10     NA   -1.61         NA
      123          123 <NA>    <NA>      2    11     NA   -1.61         NA
      124          124 <NA>    <NA>      2    12     NA   -1.61         NA
      125          125 <NA>    <NA>      3     1     NA   -1.61         NA
      126          126 <NA>    <NA>      3     2     NA   -1.61         NA
      127          127 <NA>    <NA>      3     3     NA   -1.61         NA
      128          128 <NA>    <NA>      3     4     NA   -1.61         NA
      129          129 <NA>    <NA>      3     5     NA   -1.61         NA
      130          130 <NA>    <NA>      3     6     NA   -1.61         NA
      131          131 <NA>    <NA>      3     7     NA   -1.61         NA
      132          132 <NA>    <NA>      3     8     NA   -1.61         NA
      133          133 <NA>    <NA>      3     9     NA   -1.61         NA
      134          134 <NA>    <NA>      3    10     NA   -1.61         NA
      135          135 <NA>    <NA>      3    11     NA   -1.61         NA
      136          136 <NA>    <NA>      3    12     NA   -1.61         NA
      137          137 <NA>    <NA>      4     1     NA   -1.61         NA
      138          138 <NA>    <NA>      4     2     NA   -1.61         NA
      139          139 <NA>    <NA>      4     3     NA   -1.61         NA
      140          140 <NA>    <NA>      4     4     NA   -1.61         NA
      141          141 <NA>    <NA>      4     5     NA   -1.61         NA
      142          142 <NA>    <NA>      4     6     NA   -1.61         NA
      143          143 <NA>    <NA>      4     7     NA   -1.61         NA
      144          144 <NA>    <NA>      4     8     NA   -1.61         NA
      145          145 <NA>    <NA>      4     9     NA   -1.61         NA
      146          146 <NA>    <NA>      4    10     NA   -1.61         NA
      147          147 <NA>    <NA>      4    11     NA   -1.61         NA
      148          148 <NA>    <NA>      4    12     NA   -1.61         NA
      149          149 <NA>    <NA>      5     1     NA   -1.61         NA
      150          150 <NA>    <NA>      5     2     NA   -1.61         NA
      151          151 <NA>    <NA>      5     3     NA   -1.61         NA
      152          152 <NA>    <NA>      5     4     NA   -1.61         NA
      153          153 <NA>    <NA>      5     5     NA   -1.61         NA
      154          154 <NA>    <NA>      5     6     NA   -1.61         NA
      155          155 <NA>    <NA>      5     7     NA   -1.61         NA
      156          156 <NA>    <NA>      5     8     NA   -1.61         NA
      157          157 <NA>    <NA>      5     9     NA   -1.61         NA
      158          158 <NA>    <NA>      5    10     NA   -1.61         NA
      159          159 <NA>    <NA>      5    11     NA   -1.61         NA
      160          160 <NA>    <NA>      5    12     NA   -1.61         NA
      161          161 <NA>    <NA>      6     1     NA   -1.61         NA
      162          162 <NA>    <NA>      6     2     NA   -1.61         NA
      163          163 <NA>    <NA>      6     3     NA   -1.61         NA
      164          164 <NA>    <NA>      6     4     NA   -1.61         NA
      165          165 <NA>    <NA>      6     5     NA   -1.61         NA
      166          166 <NA>    <NA>      6     6     NA   -1.61         NA
      167          167 <NA>    <NA>      6     7     NA   -1.61         NA
      168          168 <NA>    <NA>      6     8     NA   -1.61         NA
      169          169 <NA>    <NA>      6     9     NA   -1.61         NA
      170          170 <NA>    <NA>      6    10     NA   -1.61         NA
      171          171 <NA>    <NA>      6    11     NA   -1.61         NA
      172          172 <NA>    <NA>      6    12     NA   -1.61         NA
      173          173 <NA>    <NA>      7     1     NA   -1.61         NA
      174          174 <NA>    <NA>      7     2     NA   -1.61         NA
      175          175 <NA>    <NA>      7     3     NA   -1.61         NA
      176          176 <NA>    <NA>      7     4     NA   -1.61         NA
      177          177 <NA>    <NA>      7     5     NA   -1.61         NA
      178          178 <NA>    <NA>      7     6     NA   -1.61         NA
      179          179 <NA>    <NA>      7     7     NA   -1.61         NA
      180          180 <NA>    <NA>      7     8     NA   -1.61         NA
      181          181 <NA>    <NA>      7     9     NA   -1.61         NA
      182          182 <NA>    <NA>      7    10     NA   -1.61         NA
      183          183 <NA>    <NA>      7    11     NA   -1.61         NA
      184          184 <NA>    <NA>      7    12     NA   -1.61         NA
      185          185 <NA>    <NA>      8     1     NA   -1.61         NA
      186          186 <NA>    <NA>      8     2     NA   -1.61         NA
      187          187 <NA>    <NA>      8     3     NA   -1.61         NA
      188          188 <NA>    <NA>      8     4     NA   -1.61         NA
      189          189 <NA>    <NA>      8     5     NA   -1.61         NA
      190          190 <NA>    <NA>      8     6     NA   -1.61         NA
      191          191 <NA>    <NA>      8     7     NA   -1.61         NA
      192          192 <NA>    <NA>      8     8     NA   -1.61         NA
      193          193 <NA>    <NA>      8     9     NA   -1.61         NA
      194          194 <NA>    <NA>      8    10     NA   -1.61         NA
      195          195 <NA>    <NA>      8    11     NA   -1.61         NA
      196          196 <NA>    <NA>      8    12     NA   -1.61         NA
      197          197 <NA>    <NA>      9     1     NA   -1.61         NA
      198          198 <NA>    <NA>      9     2     NA   -1.61         NA
      199          199 <NA>    <NA>      9     3     NA   -1.61         NA
      200          200 <NA>    <NA>      9     4     NA   -1.61         NA
      201          201 <NA>    <NA>      9     5     NA   -1.61         NA
      202          202 <NA>    <NA>      9     6     NA   -1.61         NA
      203          203 <NA>    <NA>      9     7     NA   -1.61         NA
      204          204 <NA>    <NA>      9     8     NA   -1.61         NA
      205          205 <NA>    <NA>      9     9     NA   -1.61         NA
      206          206 <NA>    <NA>      9    10     NA   -1.61         NA
      207          207 <NA>    <NA>      9    11     NA   -1.61         NA
      208          208 <NA>    <NA>      9    12     NA   -1.61         NA
      209          209 <NA>    <NA>     10     1     NA   -1.61         NA
      210          210 <NA>    <NA>     10     2     NA   -1.61         NA
      211          211 <NA>    <NA>     10     3     NA   -1.61         NA
      212          212 <NA>    <NA>     10     4     NA   -1.61         NA
      213          213 <NA>    <NA>     10     5     NA   -1.61         NA
      214          214 <NA>    <NA>     10     6     NA   -1.61         NA
      215          215 <NA>    <NA>     10     7     NA   -1.61         NA
      216          216 <NA>    <NA>     10     8     NA   -1.61         NA
      217          217 <NA>    <NA>     10     9     NA   -1.61         NA
      218          218 <NA>    <NA>     10    10     NA   -1.61         NA
      219          219 <NA>    <NA>     10    11     NA   -1.61         NA
      220          220 <NA>    <NA>     10    12     NA   -1.61         NA
      221          221 <NA>    <NA>     11     1     NA   -1.61         NA
      222          222 <NA>    <NA>     11     2     NA   -1.61         NA
      223          223 <NA>    <NA>     11     3     NA   -1.61         NA
      224          224 <NA>    <NA>     11     4     NA   -1.61         NA
      225          225 <NA>    <NA>     11     5     NA   -1.61         NA
      226          226 <NA>    <NA>     11     6     NA   -1.61         NA
      227          227 <NA>    <NA>     11     7     NA   -1.61         NA
      228          228 <NA>    <NA>     11     8     NA   -1.61         NA
      229          229 <NA>    <NA>     11     9     NA   -1.61         NA
      230          230 <NA>    <NA>     11    10     NA   -1.61         NA
      231          231 <NA>    <NA>     11    11     NA   -1.61         NA
      232          232 <NA>    <NA>     11    12     NA   -1.61         NA
      233          233 <NA>    <NA>     12     1     NA   -1.61         NA
      234          234 <NA>    <NA>     12     2     NA   -1.61         NA
      235          235 <NA>    <NA>     12     3     NA   -1.61         NA
      236          236 <NA>    <NA>     12     4     NA   -1.61         NA
      237          237 <NA>    <NA>     12     5     NA   -1.61         NA
      238          238 <NA>    <NA>     12     6     NA   -1.61         NA
      239          239 <NA>    <NA>     12     7     NA   -1.61         NA
      240          240 <NA>    <NA>     12     8     NA   -1.61         NA
      241          241 <NA>    <NA>     12     9     NA   -1.61         NA
      242          242 <NA>    <NA>     12    10     NA   -1.61         NA
      243          243 <NA>    <NA>     12    11     NA   -1.61         NA
      244          244 <NA>    <NA>     12    12     NA   -1.61         NA
      245          245 <NA>    <NA>     13     1     NA   -1.61         NA
      246          246 <NA>    <NA>     13     2     NA   -1.61         NA
      247          247 <NA>    <NA>     13     3     NA   -1.61         NA
      248          248 <NA>    <NA>     13     4     NA   -1.61         NA
      249          249 <NA>    <NA>     13     5     NA   -1.61         NA
      250          250 <NA>    <NA>     13     6     NA   -1.61         NA
      251          251 <NA>    <NA>     13     7     NA   -1.61         NA
      252          252 <NA>    <NA>     13     8     NA   -1.61         NA
      253          253 <NA>    <NA>     13     9     NA   -1.61         NA
      254          254 <NA>    <NA>     13    10     NA   -1.61         NA
      255          255 <NA>    <NA>     13    11     NA   -1.61         NA
      256          256 <NA>    <NA>     13    12     NA   -1.61         NA
      257          257 <NA>    <NA>     14     1     NA   -1.61         NA
      258          258 <NA>    <NA>     14     2     NA   -1.61         NA
      259          259 <NA>    <NA>     14     3     NA   -1.61         NA
      260          260 <NA>    <NA>     14     4     NA   -1.61         NA
      261          261 <NA>    <NA>     14     5     NA   -1.61         NA
      262          262 <NA>    <NA>     14     6     NA   -1.61         NA
      263          263 <NA>    <NA>     14     7     NA   -1.61         NA
      264          264 <NA>    <NA>     14     8     NA   -1.61         NA
      265          265 <NA>    <NA>     14     9     NA   -1.61         NA
      266          266 <NA>    <NA>     14    10     NA   -1.61         NA
      267          267 <NA>    <NA>     14    11     NA   -1.61         NA
      268          268 <NA>    <NA>     14    12     NA   -1.61         NA
      269          269 <NA>    <NA>     15     1     NA   -1.61         NA
      270          270 <NA>    <NA>     15     2     NA   -1.61         NA
      271          271 <NA>    <NA>     15     3     NA   -1.61         NA
      272          272 <NA>    <NA>     15     4     NA   -1.61         NA
      273          273 <NA>    <NA>     15     5     NA   -1.61         NA
      274          274 <NA>    <NA>     15     6     NA   -1.61         NA
      275          275 <NA>    <NA>     15     7     NA   -1.61         NA
      276          276 <NA>    <NA>     15     8     NA   -1.61         NA
      277          277 <NA>    <NA>     15     9     NA   -1.61         NA
      278          278 <NA>    <NA>     15    10     NA   -1.61         NA
      279          279 <NA>    <NA>     15    11     NA   -1.61         NA
      280          280 <NA>    <NA>     15    12     NA   -1.61         NA
      281          281 <NA>    <NA>     16     1     NA   -1.61         NA
      282          282 <NA>    <NA>     16     2     NA   -1.61         NA
      283          283 <NA>    <NA>     16     3     NA   -1.61         NA
      284          284 <NA>    <NA>     16     4     NA   -1.61         NA
      285          285 <NA>    <NA>     16     5     NA   -1.61         NA
      286          286 <NA>    <NA>     16     6     NA   -1.61         NA
      287          287 <NA>    <NA>     16     7     NA   -1.61         NA
      288          288 <NA>    <NA>     16     8     NA   -1.61         NA
      289          289 <NA>    <NA>     16     9     NA   -1.61         NA
      290          290 <NA>    <NA>     16    10     NA   -1.61         NA
      291          291 <NA>    <NA>     16    11     NA   -1.61         NA
      292          292 <NA>    <NA>     16    12     NA   -1.61         NA
      293          293 <NA>    <NA>     17     1     NA   -1.61         NA
      294          294 <NA>    <NA>     17     2     NA   -1.61         NA
      295          295 <NA>    <NA>     17     3     NA   -1.61         NA
      296          296 <NA>    <NA>     17     4     NA   -1.61         NA
      297          297 <NA>    <NA>     17     5     NA   -1.61         NA
      298          298 <NA>    <NA>     17     6     NA   -1.61         NA
      299          299 <NA>    <NA>     17     7     NA   -1.61         NA
      300          300 <NA>    <NA>     17     8     NA   -1.61         NA
      301          301 <NA>    <NA>     17     9     NA   -1.61         NA
      302          302 <NA>    <NA>     17    10     NA   -1.61         NA
      303          303 <NA>    <NA>     17    11     NA   -1.61         NA
      304          304 <NA>    <NA>     17    12     NA   -1.61         NA
      305          305 <NA>    <NA>     18     1     NA   -1.61         NA
      306          306 <NA>    <NA>     18     2     NA   -1.61         NA
      307          307 <NA>    <NA>     18     3     NA   -1.61         NA
      308          308 <NA>    <NA>     18     4     NA   -1.61         NA
      309          309 <NA>    <NA>     18     5     NA   -1.61         NA
      310          310 <NA>    <NA>     18     6     NA   -1.61         NA
      311          311 <NA>    <NA>     18     7     NA   -1.61         NA
      312          312 <NA>    <NA>     18     8     NA   -1.61         NA
      313          313 <NA>    <NA>     18     9     NA   -1.61         NA
      314          314 <NA>    <NA>     18    10     NA   -1.61         NA
      315          315 <NA>    <NA>     18    11     NA   -1.61         NA
      316          316 <NA>    <NA>     18    12     NA   -1.61         NA
      317          317 <NA>    <NA>     19     1     NA   -1.61         NA
      318          318 <NA>    <NA>     19     2     NA   -1.61         NA
      319          319 <NA>    <NA>     19     3     NA   -1.61         NA
      320          320 <NA>    <NA>     19     4     NA   -1.61         NA
          estimation_type distribution input_type  lpdf log_sd
          <chr>           <chr>        <chr>      <dbl>  <dbl>
        1 fixed_effects   <NA>         <NA>       NA    NA
        2 fixed_effects   <NA>         <NA>       NA    NA
        3 fixed_effects   <NA>         <NA>       NA    NA
        4 fixed_effects   <NA>         <NA>       NA    NA
        5 constant        <NA>         <NA>       NA    NA
        6 fixed_effects   <NA>         <NA>       NA    NA
        7 fixed_effects   <NA>         <NA>       NA    NA
        8 fixed_effects   <NA>         <NA>       NA    NA
        9 fixed_effects   <NA>         <NA>       NA    NA
       10 fixed_effects   <NA>         <NA>       NA    NA
       11 fixed_effects   <NA>         <NA>       NA    NA
       12 fixed_effects   <NA>         <NA>       NA    NA
       13 fixed_effects   <NA>         <NA>       NA    NA
       14 fixed_effects   <NA>         <NA>       NA    NA
       15 fixed_effects   <NA>         <NA>       NA    NA
       16 fixed_effects   <NA>         <NA>       NA    NA
       17 fixed_effects   <NA>         <NA>       NA    NA
       18 fixed_effects   <NA>         <NA>       NA    NA
       19 fixed_effects   <NA>         <NA>       NA    NA
       20 fixed_effects   <NA>         <NA>       NA    NA
       21 fixed_effects   <NA>         <NA>       NA    NA
       22 fixed_effects   <NA>         <NA>       NA    NA
       23 fixed_effects   <NA>         <NA>       NA    NA
       24 fixed_effects   <NA>         <NA>       NA    NA
       25 fixed_effects   <NA>         <NA>       NA    NA
       26 fixed_effects   <NA>         <NA>       NA    NA
       27 fixed_effects   <NA>         <NA>       NA    NA
       28 fixed_effects   <NA>         <NA>       NA    NA
       29 fixed_effects   <NA>         <NA>       NA    NA
       30 fixed_effects   <NA>         <NA>       NA    NA
       31 fixed_effects   <NA>         <NA>       NA    NA
       32 fixed_effects   <NA>         <NA>       NA    NA
       33 fixed_effects   <NA>         <NA>       NA    NA
       34 fixed_effects   <NA>         <NA>       NA    NA
       35 fixed_effects   <NA>         <NA>       NA    NA
       36 fixed_effects   <NA>         <NA>       NA    NA
       37 constant        <NA>         <NA>       NA    NA
       38 constant        <NA>         <NA>       NA    NA
       39 constant        <NA>         <NA>       NA    NA
       40 constant        <NA>         <NA>       NA    NA
       41 constant        <NA>         <NA>       NA    NA
       42 constant        <NA>         <NA>       NA    NA
       43 constant        <NA>         <NA>       NA    NA
       44 constant        <NA>         <NA>       NA    NA
       45 constant        <NA>         <NA>       NA    NA
       46 constant        <NA>         <NA>       NA    NA
       47 constant        <NA>         <NA>       NA    NA
       48 constant        <NA>         <NA>       NA    NA
       49 constant        <NA>         <NA>       NA    NA
       50 constant        <NA>         <NA>       NA    NA
       51 constant        <NA>         <NA>       NA    NA
       52 constant        <NA>         <NA>       NA    NA
       53 constant        <NA>         <NA>       NA    NA
       54 constant        <NA>         <NA>       NA    NA
       55 constant        <NA>         <NA>       NA    NA
       56 constant        <NA>         <NA>       NA    NA
       57 constant        <NA>         <NA>       NA    NA
       58 constant        <NA>         <NA>       NA    NA
       59 constant        <NA>         <NA>       NA    NA
       60 constant        <NA>         <NA>       NA    NA
       61 constant        <NA>         <NA>       NA    NA
       62 constant        <NA>         <NA>       NA    NA
       63 constant        <NA>         <NA>       NA    NA
       64 constant        <NA>         <NA>       NA    NA
       65 constant        <NA>         <NA>       NA    NA
       66 constant        <NA>         <NA>       NA    NA
       67 fixed_effects   <NA>         <NA>       NA    NA
       68 constant        <NA>         <NA>       NA    NA
       69 random_effects  <NA>         <NA>       -9.91 -0.916
       70 random_effects  <NA>         <NA>       -9.91 -0.916
       71 random_effects  <NA>         <NA>       -9.91 -0.916
       72 random_effects  <NA>         <NA>       -9.91 -0.916
       73 random_effects  <NA>         <NA>       -9.91 -0.916
       74 random_effects  <NA>         <NA>       -9.91 -0.916
       75 random_effects  <NA>         <NA>       -9.91 -0.916
       76 random_effects  <NA>         <NA>       -9.91 -0.916
       77 random_effects  <NA>         <NA>       -9.91 -0.916
       78 random_effects  <NA>         <NA>       -9.91 -0.916
       79 random_effects  <NA>         <NA>       -9.91 -0.916
       80 random_effects  <NA>         <NA>       -9.91 -0.916
       81 random_effects  <NA>         <NA>       -9.91 -0.916
       82 random_effects  <NA>         <NA>       -9.91 -0.916
       83 random_effects  <NA>         <NA>       -9.91 -0.916
       84 random_effects  <NA>         <NA>       -9.91 -0.916
       85 random_effects  <NA>         <NA>       -9.91 -0.916
       86 random_effects  <NA>         <NA>       -9.91 -0.916
       87 random_effects  <NA>         <NA>       -9.91 -0.916
       88 random_effects  <NA>         <NA>       -9.91 -0.916
       89 random_effects  <NA>         <NA>       -9.91 -0.916
       90 random_effects  <NA>         <NA>       -9.91 -0.916
       91 random_effects  <NA>         <NA>       -9.91 -0.916
       92 random_effects  <NA>         <NA>       -9.91 -0.916
       93 random_effects  <NA>         <NA>       -9.91 -0.916
       94 random_effects  <NA>         <NA>       -9.91 -0.916
       95 random_effects  <NA>         <NA>       -9.91 -0.916
       96 random_effects  <NA>         <NA>       -9.91 -0.916
       97 random_effects  <NA>         <NA>       -9.91 -0.916
       98 fixed_effects   normal       <NA>       NA    NA
       99 constant        <NA>         <NA>       NA    NA
      100 constant        <NA>         <NA>       NA    NA
      101 constant        <NA>         <NA>       NA    NA
      102 constant        <NA>         <NA>       NA    NA
      103 constant        <NA>         <NA>       NA    NA
      104 constant        <NA>         <NA>       NA    NA
      105 constant        <NA>         <NA>       NA    NA
      106 constant        <NA>         <NA>       NA    NA
      107 constant        <NA>         <NA>       NA    NA
      108 constant        <NA>         <NA>       NA    NA
      109 constant        <NA>         <NA>       NA    NA
      110 constant        <NA>         <NA>       NA    NA
      111 constant        <NA>         <NA>       NA    NA
      112 constant        <NA>         <NA>       NA    NA
      113 constant        <NA>         <NA>       NA    NA
      114 constant        <NA>         <NA>       NA    NA
      115 constant        <NA>         <NA>       NA    NA
      116 constant        <NA>         <NA>       NA    NA
      117 constant        <NA>         <NA>       NA    NA
      118 constant        <NA>         <NA>       NA    NA
      119 constant        <NA>         <NA>       NA    NA
      120 constant        <NA>         <NA>       NA    NA
      121 constant        <NA>         <NA>       NA    NA
      122 constant        <NA>         <NA>       NA    NA
      123 constant        <NA>         <NA>       NA    NA
      124 constant        <NA>         <NA>       NA    NA
      125 constant        <NA>         <NA>       NA    NA
      126 constant        <NA>         <NA>       NA    NA
      127 constant        <NA>         <NA>       NA    NA
      128 constant        <NA>         <NA>       NA    NA
      129 constant        <NA>         <NA>       NA    NA
      130 constant        <NA>         <NA>       NA    NA
      131 constant        <NA>         <NA>       NA    NA
      132 constant        <NA>         <NA>       NA    NA
      133 constant        <NA>         <NA>       NA    NA
      134 constant        <NA>         <NA>       NA    NA
      135 constant        <NA>         <NA>       NA    NA
      136 constant        <NA>         <NA>       NA    NA
      137 constant        <NA>         <NA>       NA    NA
      138 constant        <NA>         <NA>       NA    NA
      139 constant        <NA>         <NA>       NA    NA
      140 constant        <NA>         <NA>       NA    NA
      141 constant        <NA>         <NA>       NA    NA
      142 constant        <NA>         <NA>       NA    NA
      143 constant        <NA>         <NA>       NA    NA
      144 constant        <NA>         <NA>       NA    NA
      145 constant        <NA>         <NA>       NA    NA
      146 constant        <NA>         <NA>       NA    NA
      147 constant        <NA>         <NA>       NA    NA
      148 constant        <NA>         <NA>       NA    NA
      149 constant        <NA>         <NA>       NA    NA
      150 constant        <NA>         <NA>       NA    NA
      151 constant        <NA>         <NA>       NA    NA
      152 constant        <NA>         <NA>       NA    NA
      153 constant        <NA>         <NA>       NA    NA
      154 constant        <NA>         <NA>       NA    NA
      155 constant        <NA>         <NA>       NA    NA
      156 constant        <NA>         <NA>       NA    NA
      157 constant        <NA>         <NA>       NA    NA
      158 constant        <NA>         <NA>       NA    NA
      159 constant        <NA>         <NA>       NA    NA
      160 constant        <NA>         <NA>       NA    NA
      161 constant        <NA>         <NA>       NA    NA
      162 constant        <NA>         <NA>       NA    NA
      163 constant        <NA>         <NA>       NA    NA
      164 constant        <NA>         <NA>       NA    NA
      165 constant        <NA>         <NA>       NA    NA
      166 constant        <NA>         <NA>       NA    NA
      167 constant        <NA>         <NA>       NA    NA
      168 constant        <NA>         <NA>       NA    NA
      169 constant        <NA>         <NA>       NA    NA
      170 constant        <NA>         <NA>       NA    NA
      171 constant        <NA>         <NA>       NA    NA
      172 constant        <NA>         <NA>       NA    NA
      173 constant        <NA>         <NA>       NA    NA
      174 constant        <NA>         <NA>       NA    NA
      175 constant        <NA>         <NA>       NA    NA
      176 constant        <NA>         <NA>       NA    NA
      177 constant        <NA>         <NA>       NA    NA
      178 constant        <NA>         <NA>       NA    NA
      179 constant        <NA>         <NA>       NA    NA
      180 constant        <NA>         <NA>       NA    NA
      181 constant        <NA>         <NA>       NA    NA
      182 constant        <NA>         <NA>       NA    NA
      183 constant        <NA>         <NA>       NA    NA
      184 constant        <NA>         <NA>       NA    NA
      185 constant        <NA>         <NA>       NA    NA
      186 constant        <NA>         <NA>       NA    NA
      187 constant        <NA>         <NA>       NA    NA
      188 constant        <NA>         <NA>       NA    NA
      189 constant        <NA>         <NA>       NA    NA
      190 constant        <NA>         <NA>       NA    NA
      191 constant        <NA>         <NA>       NA    NA
      192 constant        <NA>         <NA>       NA    NA
      193 constant        <NA>         <NA>       NA    NA
      194 constant        <NA>         <NA>       NA    NA
      195 constant        <NA>         <NA>       NA    NA
      196 constant        <NA>         <NA>       NA    NA
      197 constant        <NA>         <NA>       NA    NA
      198 constant        <NA>         <NA>       NA    NA
      199 constant        <NA>         <NA>       NA    NA
      200 constant        <NA>         <NA>       NA    NA
      201 constant        <NA>         <NA>       NA    NA
      202 constant        <NA>         <NA>       NA    NA
      203 constant        <NA>         <NA>       NA    NA
      204 constant        <NA>         <NA>       NA    NA
      205 constant        <NA>         <NA>       NA    NA
      206 constant        <NA>         <NA>       NA    NA
      207 constant        <NA>         <NA>       NA    NA
      208 constant        <NA>         <NA>       NA    NA
      209 constant        <NA>         <NA>       NA    NA
      210 constant        <NA>         <NA>       NA    NA
      211 constant        <NA>         <NA>       NA    NA
      212 constant        <NA>         <NA>       NA    NA
      213 constant        <NA>         <NA>       NA    NA
      214 constant        <NA>         <NA>       NA    NA
      215 constant        <NA>         <NA>       NA    NA
      216 constant        <NA>         <NA>       NA    NA
      217 constant        <NA>         <NA>       NA    NA
      218 constant        <NA>         <NA>       NA    NA
      219 constant        <NA>         <NA>       NA    NA
      220 constant        <NA>         <NA>       NA    NA
      221 constant        <NA>         <NA>       NA    NA
      222 constant        <NA>         <NA>       NA    NA
      223 constant        <NA>         <NA>       NA    NA
      224 constant        <NA>         <NA>       NA    NA
      225 constant        <NA>         <NA>       NA    NA
      226 constant        <NA>         <NA>       NA    NA
      227 constant        <NA>         <NA>       NA    NA
      228 constant        <NA>         <NA>       NA    NA
      229 constant        <NA>         <NA>       NA    NA
      230 constant        <NA>         <NA>       NA    NA
      231 constant        <NA>         <NA>       NA    NA
      232 constant        <NA>         <NA>       NA    NA
      233 constant        <NA>         <NA>       NA    NA
      234 constant        <NA>         <NA>       NA    NA
      235 constant        <NA>         <NA>       NA    NA
      236 constant        <NA>         <NA>       NA    NA
      237 constant        <NA>         <NA>       NA    NA
      238 constant        <NA>         <NA>       NA    NA
      239 constant        <NA>         <NA>       NA    NA
      240 constant        <NA>         <NA>       NA    NA
      241 constant        <NA>         <NA>       NA    NA
      242 constant        <NA>         <NA>       NA    NA
      243 constant        <NA>         <NA>       NA    NA
      244 constant        <NA>         <NA>       NA    NA
      245 constant        <NA>         <NA>       NA    NA
      246 constant        <NA>         <NA>       NA    NA
      247 constant        <NA>         <NA>       NA    NA
      248 constant        <NA>         <NA>       NA    NA
      249 constant        <NA>         <NA>       NA    NA
      250 constant        <NA>         <NA>       NA    NA
      251 constant        <NA>         <NA>       NA    NA
      252 constant        <NA>         <NA>       NA    NA
      253 constant        <NA>         <NA>       NA    NA
      254 constant        <NA>         <NA>       NA    NA
      255 constant        <NA>         <NA>       NA    NA
      256 constant        <NA>         <NA>       NA    NA
      257 constant        <NA>         <NA>       NA    NA
      258 constant        <NA>         <NA>       NA    NA
      259 constant        <NA>         <NA>       NA    NA
      260 constant        <NA>         <NA>       NA    NA
      261 constant        <NA>         <NA>       NA    NA
      262 constant        <NA>         <NA>       NA    NA
      263 constant        <NA>         <NA>       NA    NA
      264 constant        <NA>         <NA>       NA    NA
      265 constant        <NA>         <NA>       NA    NA
      266 constant        <NA>         <NA>       NA    NA
      267 constant        <NA>         <NA>       NA    NA
      268 constant        <NA>         <NA>       NA    NA
      269 constant        <NA>         <NA>       NA    NA
      270 constant        <NA>         <NA>       NA    NA
      271 constant        <NA>         <NA>       NA    NA
      272 constant        <NA>         <NA>       NA    NA
      273 constant        <NA>         <NA>       NA    NA
      274 constant        <NA>         <NA>       NA    NA
      275 constant        <NA>         <NA>       NA    NA
      276 constant        <NA>         <NA>       NA    NA
      277 constant        <NA>         <NA>       NA    NA
      278 constant        <NA>         <NA>       NA    NA
      279 constant        <NA>         <NA>       NA    NA
      280 constant        <NA>         <NA>       NA    NA
      281 constant        <NA>         <NA>       NA    NA
      282 constant        <NA>         <NA>       NA    NA
      283 constant        <NA>         <NA>       NA    NA
      284 constant        <NA>         <NA>       NA    NA
      285 constant        <NA>         <NA>       NA    NA
      286 constant        <NA>         <NA>       NA    NA
      287 constant        <NA>         <NA>       NA    NA
      288 constant        <NA>         <NA>       NA    NA
      289 constant        <NA>         <NA>       NA    NA
      290 constant        <NA>         <NA>       NA    NA
      291 constant        <NA>         <NA>       NA    NA
      292 constant        <NA>         <NA>       NA    NA
      293 constant        <NA>         <NA>       NA    NA
      294 constant        <NA>         <NA>       NA    NA
      295 constant        <NA>         <NA>       NA    NA
      296 constant        <NA>         <NA>       NA    NA
      297 constant        <NA>         <NA>       NA    NA
      298 constant        <NA>         <NA>       NA    NA
      299 constant        <NA>         <NA>       NA    NA
      300 constant        <NA>         <NA>       NA    NA
      301 constant        <NA>         <NA>       NA    NA
      302 constant        <NA>         <NA>       NA    NA
      303 constant        <NA>         <NA>       NA    NA
      304 constant        <NA>         <NA>       NA    NA
      305 constant        <NA>         <NA>       NA    NA
      306 constant        <NA>         <NA>       NA    NA
      307 constant        <NA>         <NA>       NA    NA
      308 constant        <NA>         <NA>       NA    NA
      309 constant        <NA>         <NA>       NA    NA
      310 constant        <NA>         <NA>       NA    NA
      311 constant        <NA>         <NA>       NA    NA
      312 constant        <NA>         <NA>       NA    NA
      313 constant        <NA>         <NA>       NA    NA
      314 constant        <NA>         <NA>       NA    NA
      315 constant        <NA>         <NA>       NA    NA
      316 constant        <NA>         <NA>       NA    NA
      317 constant        <NA>         <NA>       NA    NA
      318 constant        <NA>         <NA>       NA    NA
      319 constant        <NA>         <NA>       NA    NA
      320 constant        <NA>         <NA>       NA    NA
      # i 13,647 more rows

# `get_estimates()` works with estimation run

    Code
      estimates_snapshot <- dplyr::select(estimates_big_optimized, -estimated,
        -expected, -uncertainty, -gradient, -likelihood, -log_like_cv)
      estimates_snapshot_lines <- capture.output(print(estimates_snapshot, n = 320,
        width = Inf))
      cat(trimws(estimates_snapshot_lines, which = "right"), sep = "\n")
    Output
      # A tibble: 13,967 x 19
          module_name module_id module_type  label            type   type_id
          <chr>           <int> <chr>        <chr>            <chr>    <int>
        1 Selectivity         1 Logistic     inflection_point vector      NA
        2 Selectivity         1 Logistic     slope            vector      NA
        3 Selectivity         2 Logistic     inflection_point vector      NA
        4 Selectivity         2 Logistic     slope            vector      NA
        5 Fleet               1 <NA>         log_q            vector      NA
        6 Fleet               1 <NA>         log_Fmort        vector      NA
        7 Fleet               1 <NA>         log_Fmort        vector      NA
        8 Fleet               1 <NA>         log_Fmort        vector      NA
        9 Fleet               1 <NA>         log_Fmort        vector      NA
       10 Fleet               1 <NA>         log_Fmort        vector      NA
       11 Fleet               1 <NA>         log_Fmort        vector      NA
       12 Fleet               1 <NA>         log_Fmort        vector      NA
       13 Fleet               1 <NA>         log_Fmort        vector      NA
       14 Fleet               1 <NA>         log_Fmort        vector      NA
       15 Fleet               1 <NA>         log_Fmort        vector      NA
       16 Fleet               1 <NA>         log_Fmort        vector      NA
       17 Fleet               1 <NA>         log_Fmort        vector      NA
       18 Fleet               1 <NA>         log_Fmort        vector      NA
       19 Fleet               1 <NA>         log_Fmort        vector      NA
       20 Fleet               1 <NA>         log_Fmort        vector      NA
       21 Fleet               1 <NA>         log_Fmort        vector      NA
       22 Fleet               1 <NA>         log_Fmort        vector      NA
       23 Fleet               1 <NA>         log_Fmort        vector      NA
       24 Fleet               1 <NA>         log_Fmort        vector      NA
       25 Fleet               1 <NA>         log_Fmort        vector      NA
       26 Fleet               1 <NA>         log_Fmort        vector      NA
       27 Fleet               1 <NA>         log_Fmort        vector      NA
       28 Fleet               1 <NA>         log_Fmort        vector      NA
       29 Fleet               1 <NA>         log_Fmort        vector      NA
       30 Fleet               1 <NA>         log_Fmort        vector      NA
       31 Fleet               1 <NA>         log_Fmort        vector      NA
       32 Fleet               1 <NA>         log_Fmort        vector      NA
       33 Fleet               1 <NA>         log_Fmort        vector      NA
       34 Fleet               1 <NA>         log_Fmort        vector      NA
       35 Fleet               1 <NA>         log_Fmort        vector      NA
       36 Fleet               2 <NA>         log_q            vector      NA
       37 Fleet               2 <NA>         log_Fmort        vector      NA
       38 Fleet               2 <NA>         log_Fmort        vector      NA
       39 Fleet               2 <NA>         log_Fmort        vector      NA
       40 Fleet               2 <NA>         log_Fmort        vector      NA
       41 Fleet               2 <NA>         log_Fmort        vector      NA
       42 Fleet               2 <NA>         log_Fmort        vector      NA
       43 Fleet               2 <NA>         log_Fmort        vector      NA
       44 Fleet               2 <NA>         log_Fmort        vector      NA
       45 Fleet               2 <NA>         log_Fmort        vector      NA
       46 Fleet               2 <NA>         log_Fmort        vector      NA
       47 Fleet               2 <NA>         log_Fmort        vector      NA
       48 Fleet               2 <NA>         log_Fmort        vector      NA
       49 Fleet               2 <NA>         log_Fmort        vector      NA
       50 Fleet               2 <NA>         log_Fmort        vector      NA
       51 Fleet               2 <NA>         log_Fmort        vector      NA
       52 Fleet               2 <NA>         log_Fmort        vector      NA
       53 Fleet               2 <NA>         log_Fmort        vector      NA
       54 Fleet               2 <NA>         log_Fmort        vector      NA
       55 Fleet               2 <NA>         log_Fmort        vector      NA
       56 Fleet               2 <NA>         log_Fmort        vector      NA
       57 Fleet               2 <NA>         log_Fmort        vector      NA
       58 Fleet               2 <NA>         log_Fmort        vector      NA
       59 Fleet               2 <NA>         log_Fmort        vector      NA
       60 Fleet               2 <NA>         log_Fmort        vector      NA
       61 Fleet               2 <NA>         log_Fmort        vector      NA
       62 Fleet               2 <NA>         log_Fmort        vector      NA
       63 Fleet               2 <NA>         log_Fmort        vector      NA
       64 Fleet               2 <NA>         log_Fmort        vector      NA
       65 Fleet               2 <NA>         log_Fmort        vector      NA
       66 Fleet               2 <NA>         log_Fmort        vector      NA
       67 Recruitment         1 BevertonHolt log_rzero        vector      NA
       68 Recruitment         1 BevertonHolt logit_steep      vector      NA
       69 Recruitment         1 BevertonHolt log_devs         vector      NA
       70 Recruitment         1 BevertonHolt log_devs         vector      NA
       71 Recruitment         1 BevertonHolt log_devs         vector      NA
       72 Recruitment         1 BevertonHolt log_devs         vector      NA
       73 Recruitment         1 BevertonHolt log_devs         vector      NA
       74 Recruitment         1 BevertonHolt log_devs         vector      NA
       75 Recruitment         1 BevertonHolt log_devs         vector      NA
       76 Recruitment         1 BevertonHolt log_devs         vector      NA
       77 Recruitment         1 BevertonHolt log_devs         vector      NA
       78 Recruitment         1 BevertonHolt log_devs         vector      NA
       79 Recruitment         1 BevertonHolt log_devs         vector      NA
       80 Recruitment         1 BevertonHolt log_devs         vector      NA
       81 Recruitment         1 BevertonHolt log_devs         vector      NA
       82 Recruitment         1 BevertonHolt log_devs         vector      NA
       83 Recruitment         1 BevertonHolt log_devs         vector      NA
       84 Recruitment         1 BevertonHolt log_devs         vector      NA
       85 Recruitment         1 BevertonHolt log_devs         vector      NA
       86 Recruitment         1 BevertonHolt log_devs         vector      NA
       87 Recruitment         1 BevertonHolt log_devs         vector      NA
       88 Recruitment         1 BevertonHolt log_devs         vector      NA
       89 Recruitment         1 BevertonHolt log_devs         vector      NA
       90 Recruitment         1 BevertonHolt log_devs         vector      NA
       91 Recruitment         1 BevertonHolt log_devs         vector      NA
       92 Recruitment         1 BevertonHolt log_devs         vector      NA
       93 Recruitment         1 BevertonHolt log_devs         vector      NA
       94 Recruitment         1 BevertonHolt log_devs         vector      NA
       95 Recruitment         1 BevertonHolt log_devs         vector      NA
       96 Recruitment         1 BevertonHolt log_devs         vector      NA
       97 Recruitment         1 BevertonHolt log_devs         vector      NA
       98 Recruitment         1 BevertonHolt log_sd           vector      NA
       99 Maturity            1 Logistic     inflection_point vector      NA
      100 Maturity            1 Logistic     slope            vector      NA
      101 Population         NA <NA>         log_M            vector      NA
      102 Population         NA <NA>         log_M            vector      NA
      103 Population         NA <NA>         log_M            vector      NA
      104 Population         NA <NA>         log_M            vector      NA
      105 Population         NA <NA>         log_M            vector      NA
      106 Population         NA <NA>         log_M            vector      NA
      107 Population         NA <NA>         log_M            vector      NA
      108 Population         NA <NA>         log_M            vector      NA
      109 Population         NA <NA>         log_M            vector      NA
      110 Population         NA <NA>         log_M            vector      NA
      111 Population         NA <NA>         log_M            vector      NA
      112 Population         NA <NA>         log_M            vector      NA
      113 Population         NA <NA>         log_M            vector      NA
      114 Population         NA <NA>         log_M            vector      NA
      115 Population         NA <NA>         log_M            vector      NA
      116 Population         NA <NA>         log_M            vector      NA
      117 Population         NA <NA>         log_M            vector      NA
      118 Population         NA <NA>         log_M            vector      NA
      119 Population         NA <NA>         log_M            vector      NA
      120 Population         NA <NA>         log_M            vector      NA
      121 Population         NA <NA>         log_M            vector      NA
      122 Population         NA <NA>         log_M            vector      NA
      123 Population         NA <NA>         log_M            vector      NA
      124 Population         NA <NA>         log_M            vector      NA
      125 Population         NA <NA>         log_M            vector      NA
      126 Population         NA <NA>         log_M            vector      NA
      127 Population         NA <NA>         log_M            vector      NA
      128 Population         NA <NA>         log_M            vector      NA
      129 Population         NA <NA>         log_M            vector      NA
      130 Population         NA <NA>         log_M            vector      NA
      131 Population         NA <NA>         log_M            vector      NA
      132 Population         NA <NA>         log_M            vector      NA
      133 Population         NA <NA>         log_M            vector      NA
      134 Population         NA <NA>         log_M            vector      NA
      135 Population         NA <NA>         log_M            vector      NA
      136 Population         NA <NA>         log_M            vector      NA
      137 Population         NA <NA>         log_M            vector      NA
      138 Population         NA <NA>         log_M            vector      NA
      139 Population         NA <NA>         log_M            vector      NA
      140 Population         NA <NA>         log_M            vector      NA
      141 Population         NA <NA>         log_M            vector      NA
      142 Population         NA <NA>         log_M            vector      NA
      143 Population         NA <NA>         log_M            vector      NA
      144 Population         NA <NA>         log_M            vector      NA
      145 Population         NA <NA>         log_M            vector      NA
      146 Population         NA <NA>         log_M            vector      NA
      147 Population         NA <NA>         log_M            vector      NA
      148 Population         NA <NA>         log_M            vector      NA
      149 Population         NA <NA>         log_M            vector      NA
      150 Population         NA <NA>         log_M            vector      NA
      151 Population         NA <NA>         log_M            vector      NA
      152 Population         NA <NA>         log_M            vector      NA
      153 Population         NA <NA>         log_M            vector      NA
      154 Population         NA <NA>         log_M            vector      NA
      155 Population         NA <NA>         log_M            vector      NA
      156 Population         NA <NA>         log_M            vector      NA
      157 Population         NA <NA>         log_M            vector      NA
      158 Population         NA <NA>         log_M            vector      NA
      159 Population         NA <NA>         log_M            vector      NA
      160 Population         NA <NA>         log_M            vector      NA
      161 Population         NA <NA>         log_M            vector      NA
      162 Population         NA <NA>         log_M            vector      NA
      163 Population         NA <NA>         log_M            vector      NA
      164 Population         NA <NA>         log_M            vector      NA
      165 Population         NA <NA>         log_M            vector      NA
      166 Population         NA <NA>         log_M            vector      NA
      167 Population         NA <NA>         log_M            vector      NA
      168 Population         NA <NA>         log_M            vector      NA
      169 Population         NA <NA>         log_M            vector      NA
      170 Population         NA <NA>         log_M            vector      NA
      171 Population         NA <NA>         log_M            vector      NA
      172 Population         NA <NA>         log_M            vector      NA
      173 Population         NA <NA>         log_M            vector      NA
      174 Population         NA <NA>         log_M            vector      NA
      175 Population         NA <NA>         log_M            vector      NA
      176 Population         NA <NA>         log_M            vector      NA
      177 Population         NA <NA>         log_M            vector      NA
      178 Population         NA <NA>         log_M            vector      NA
      179 Population         NA <NA>         log_M            vector      NA
      180 Population         NA <NA>         log_M            vector      NA
      181 Population         NA <NA>         log_M            vector      NA
      182 Population         NA <NA>         log_M            vector      NA
      183 Population         NA <NA>         log_M            vector      NA
      184 Population         NA <NA>         log_M            vector      NA
      185 Population         NA <NA>         log_M            vector      NA
      186 Population         NA <NA>         log_M            vector      NA
      187 Population         NA <NA>         log_M            vector      NA
      188 Population         NA <NA>         log_M            vector      NA
      189 Population         NA <NA>         log_M            vector      NA
      190 Population         NA <NA>         log_M            vector      NA
      191 Population         NA <NA>         log_M            vector      NA
      192 Population         NA <NA>         log_M            vector      NA
      193 Population         NA <NA>         log_M            vector      NA
      194 Population         NA <NA>         log_M            vector      NA
      195 Population         NA <NA>         log_M            vector      NA
      196 Population         NA <NA>         log_M            vector      NA
      197 Population         NA <NA>         log_M            vector      NA
      198 Population         NA <NA>         log_M            vector      NA
      199 Population         NA <NA>         log_M            vector      NA
      200 Population         NA <NA>         log_M            vector      NA
      201 Population         NA <NA>         log_M            vector      NA
      202 Population         NA <NA>         log_M            vector      NA
      203 Population         NA <NA>         log_M            vector      NA
      204 Population         NA <NA>         log_M            vector      NA
      205 Population         NA <NA>         log_M            vector      NA
      206 Population         NA <NA>         log_M            vector      NA
      207 Population         NA <NA>         log_M            vector      NA
      208 Population         NA <NA>         log_M            vector      NA
      209 Population         NA <NA>         log_M            vector      NA
      210 Population         NA <NA>         log_M            vector      NA
      211 Population         NA <NA>         log_M            vector      NA
      212 Population         NA <NA>         log_M            vector      NA
      213 Population         NA <NA>         log_M            vector      NA
      214 Population         NA <NA>         log_M            vector      NA
      215 Population         NA <NA>         log_M            vector      NA
      216 Population         NA <NA>         log_M            vector      NA
      217 Population         NA <NA>         log_M            vector      NA
      218 Population         NA <NA>         log_M            vector      NA
      219 Population         NA <NA>         log_M            vector      NA
      220 Population         NA <NA>         log_M            vector      NA
      221 Population         NA <NA>         log_M            vector      NA
      222 Population         NA <NA>         log_M            vector      NA
      223 Population         NA <NA>         log_M            vector      NA
      224 Population         NA <NA>         log_M            vector      NA
      225 Population         NA <NA>         log_M            vector      NA
      226 Population         NA <NA>         log_M            vector      NA
      227 Population         NA <NA>         log_M            vector      NA
      228 Population         NA <NA>         log_M            vector      NA
      229 Population         NA <NA>         log_M            vector      NA
      230 Population         NA <NA>         log_M            vector      NA
      231 Population         NA <NA>         log_M            vector      NA
      232 Population         NA <NA>         log_M            vector      NA
      233 Population         NA <NA>         log_M            vector      NA
      234 Population         NA <NA>         log_M            vector      NA
      235 Population         NA <NA>         log_M            vector      NA
      236 Population         NA <NA>         log_M            vector      NA
      237 Population         NA <NA>         log_M            vector      NA
      238 Population         NA <NA>         log_M            vector      NA
      239 Population         NA <NA>         log_M            vector      NA
      240 Population         NA <NA>         log_M            vector      NA
      241 Population         NA <NA>         log_M            vector      NA
      242 Population         NA <NA>         log_M            vector      NA
      243 Population         NA <NA>         log_M            vector      NA
      244 Population         NA <NA>         log_M            vector      NA
      245 Population         NA <NA>         log_M            vector      NA
      246 Population         NA <NA>         log_M            vector      NA
      247 Population         NA <NA>         log_M            vector      NA
      248 Population         NA <NA>         log_M            vector      NA
      249 Population         NA <NA>         log_M            vector      NA
      250 Population         NA <NA>         log_M            vector      NA
      251 Population         NA <NA>         log_M            vector      NA
      252 Population         NA <NA>         log_M            vector      NA
      253 Population         NA <NA>         log_M            vector      NA
      254 Population         NA <NA>         log_M            vector      NA
      255 Population         NA <NA>         log_M            vector      NA
      256 Population         NA <NA>         log_M            vector      NA
      257 Population         NA <NA>         log_M            vector      NA
      258 Population         NA <NA>         log_M            vector      NA
      259 Population         NA <NA>         log_M            vector      NA
      260 Population         NA <NA>         log_M            vector      NA
      261 Population         NA <NA>         log_M            vector      NA
      262 Population         NA <NA>         log_M            vector      NA
      263 Population         NA <NA>         log_M            vector      NA
      264 Population         NA <NA>         log_M            vector      NA
      265 Population         NA <NA>         log_M            vector      NA
      266 Population         NA <NA>         log_M            vector      NA
      267 Population         NA <NA>         log_M            vector      NA
      268 Population         NA <NA>         log_M            vector      NA
      269 Population         NA <NA>         log_M            vector      NA
      270 Population         NA <NA>         log_M            vector      NA
      271 Population         NA <NA>         log_M            vector      NA
      272 Population         NA <NA>         log_M            vector      NA
      273 Population         NA <NA>         log_M            vector      NA
      274 Population         NA <NA>         log_M            vector      NA
      275 Population         NA <NA>         log_M            vector      NA
      276 Population         NA <NA>         log_M            vector      NA
      277 Population         NA <NA>         log_M            vector      NA
      278 Population         NA <NA>         log_M            vector      NA
      279 Population         NA <NA>         log_M            vector      NA
      280 Population         NA <NA>         log_M            vector      NA
      281 Population         NA <NA>         log_M            vector      NA
      282 Population         NA <NA>         log_M            vector      NA
      283 Population         NA <NA>         log_M            vector      NA
      284 Population         NA <NA>         log_M            vector      NA
      285 Population         NA <NA>         log_M            vector      NA
      286 Population         NA <NA>         log_M            vector      NA
      287 Population         NA <NA>         log_M            vector      NA
      288 Population         NA <NA>         log_M            vector      NA
      289 Population         NA <NA>         log_M            vector      NA
      290 Population         NA <NA>         log_M            vector      NA
      291 Population         NA <NA>         log_M            vector      NA
      292 Population         NA <NA>         log_M            vector      NA
      293 Population         NA <NA>         log_M            vector      NA
      294 Population         NA <NA>         log_M            vector      NA
      295 Population         NA <NA>         log_M            vector      NA
      296 Population         NA <NA>         log_M            vector      NA
      297 Population         NA <NA>         log_M            vector      NA
      298 Population         NA <NA>         log_M            vector      NA
      299 Population         NA <NA>         log_M            vector      NA
      300 Population         NA <NA>         log_M            vector      NA
      301 Population         NA <NA>         log_M            vector      NA
      302 Population         NA <NA>         log_M            vector      NA
      303 Population         NA <NA>         log_M            vector      NA
      304 Population         NA <NA>         log_M            vector      NA
      305 Population         NA <NA>         log_M            vector      NA
      306 Population         NA <NA>         log_M            vector      NA
      307 Population         NA <NA>         log_M            vector      NA
      308 Population         NA <NA>         log_M            vector      NA
      309 Population         NA <NA>         log_M            vector      NA
      310 Population         NA <NA>         log_M            vector      NA
      311 Population         NA <NA>         log_M            vector      NA
      312 Population         NA <NA>         log_M            vector      NA
      313 Population         NA <NA>         log_M            vector      NA
      314 Population         NA <NA>         log_M            vector      NA
      315 Population         NA <NA>         log_M            vector      NA
      316 Population         NA <NA>         log_M            vector      NA
      317 Population         NA <NA>         log_M            vector      NA
      318 Population         NA <NA>         log_M            vector      NA
      319 Population         NA <NA>         log_M            vector      NA
      320 Population         NA <NA>         log_M            vector      NA
          parameter_id fleet   sex    year   age length     input observed
                 <int> <chr>   <chr> <int> <dbl>  <dbl>     <dbl>    <dbl>
        1            1 fleet1  <NA>     NA    NA     NA    2            NA
        2            2 fleet1  <NA>     NA    NA     NA    1            NA
        3            3 survey1 <NA>     NA    NA     NA    1.5          NA
        4            4 survey1 <NA>     NA    NA     NA    2            NA
        5            5 fleet1  <NA>     NA    NA     NA    0            NA
        6            6 fleet1  <NA>      1    NA     NA   -4.66         NA
        7            7 fleet1  <NA>      2    NA     NA   -3.60         NA
        8            8 fleet1  <NA>      3    NA     NA   -3.10         NA
        9            9 fleet1  <NA>      4    NA     NA   -2.80         NA
       10           10 fleet1  <NA>      5    NA     NA   -3.02         NA
       11           11 fleet1  <NA>      6    NA     NA   -2.44         NA
       12           12 fleet1  <NA>      7    NA     NA   -2.43         NA
       13           13 fleet1  <NA>      8    NA     NA   -1.68         NA
       14           14 fleet1  <NA>      9    NA     NA   -2.22         NA
       15           15 fleet1  <NA>     10    NA     NA   -2.02         NA
       16           16 fleet1  <NA>     11    NA     NA   -1.89         NA
       17           17 fleet1  <NA>     12    NA     NA   -1.82         NA
       18           18 fleet1  <NA>     13    NA     NA   -2.15         NA
       19           19 fleet1  <NA>     14    NA     NA   -1.78         NA
       20           20 fleet1  <NA>     15    NA     NA   -1.71         NA
       21           21 fleet1  <NA>     16    NA     NA   -1.82         NA
       22           22 fleet1  <NA>     17    NA     NA   -1.16         NA
       23           23 fleet1  <NA>     18    NA     NA   -1.36         NA
       24           24 fleet1  <NA>     19    NA     NA   -1.37         NA
       25           25 fleet1  <NA>     20    NA     NA   -1.38         NA
       26           26 fleet1  <NA>     21    NA     NA   -1.05         NA
       27           27 fleet1  <NA>     22    NA     NA   -1.37         NA
       28           28 fleet1  <NA>     23    NA     NA   -0.871        NA
       29           29 fleet1  <NA>     24    NA     NA   -1.06         NA
       30           30 fleet1  <NA>     25    NA     NA   -1.07         NA
       31           31 fleet1  <NA>     26    NA     NA   -1.16         NA
       32           32 fleet1  <NA>     27    NA     NA   -1.18         NA
       33           33 fleet1  <NA>     28    NA     NA   -0.840        NA
       34           34 fleet1  <NA>     29    NA     NA   -1.11         NA
       35           35 fleet1  <NA>     30    NA     NA   -0.694        NA
       36           36 survey1 <NA>     NA    NA     NA  -14.9          NA
       37           37 survey1 <NA>      1    NA     NA -200            NA
       38           38 survey1 <NA>      2    NA     NA -200            NA
       39           39 survey1 <NA>      3    NA     NA -200            NA
       40           40 survey1 <NA>      4    NA     NA -200            NA
       41           41 survey1 <NA>      5    NA     NA -200            NA
       42           42 survey1 <NA>      6    NA     NA -200            NA
       43           43 survey1 <NA>      7    NA     NA -200            NA
       44           44 survey1 <NA>      8    NA     NA -200            NA
       45           45 survey1 <NA>      9    NA     NA -200            NA
       46           46 survey1 <NA>     10    NA     NA -200            NA
       47           47 survey1 <NA>     11    NA     NA -200            NA
       48           48 survey1 <NA>     12    NA     NA -200            NA
       49           49 survey1 <NA>     13    NA     NA -200            NA
       50           50 survey1 <NA>     14    NA     NA -200            NA
       51           51 survey1 <NA>     15    NA     NA -200            NA
       52           52 survey1 <NA>     16    NA     NA -200            NA
       53           53 survey1 <NA>     17    NA     NA -200            NA
       54           54 survey1 <NA>     18    NA     NA -200            NA
       55           55 survey1 <NA>     19    NA     NA -200            NA
       56           56 survey1 <NA>     20    NA     NA -200            NA
       57           57 survey1 <NA>     21    NA     NA -200            NA
       58           58 survey1 <NA>     22    NA     NA -200            NA
       59           59 survey1 <NA>     23    NA     NA -200            NA
       60           60 survey1 <NA>     24    NA     NA -200            NA
       61           61 survey1 <NA>     25    NA     NA -200            NA
       62           62 survey1 <NA>     26    NA     NA -200            NA
       63           63 survey1 <NA>     27    NA     NA -200            NA
       64           64 survey1 <NA>     28    NA     NA -200            NA
       65           65 survey1 <NA>     29    NA     NA -200            NA
       66           66 survey1 <NA>     30    NA     NA -200            NA
       67           67 <NA>    <NA>     NA    NA     NA   13.8          NA
       68           68 <NA>    <NA>     NA    NA     NA    0.788        NA
       69           69 <NA>    <NA>      2    NA     NA    0.438        NA
       70           70 <NA>    <NA>      3    NA     NA   -0.133        NA
       71           71 <NA>    <NA>      4    NA     NA   -0.433        NA
       72           72 <NA>    <NA>      5    NA     NA    0.649        NA
       73           73 <NA>    <NA>      6    NA     NA    0.506        NA
       74           74 <NA>    <NA>      7    NA     NA   -0.0696       NA
       75           75 <NA>    <NA>      8    NA     NA    0.302        NA
       76           76 <NA>    <NA>      9    NA     NA   -0.0826       NA
       77           77 <NA>    <NA>     10    NA     NA    0.207        NA
       78           78 <NA>    <NA>     11    NA     NA    0.153        NA
       79           79 <NA>    <NA>     12    NA     NA   -0.217        NA
       80           80 <NA>    <NA>     13    NA     NA   -0.133        NA
       81           81 <NA>    <NA>     14    NA     NA    0.112        NA
       82           82 <NA>    <NA>     15    NA     NA   -0.107        NA
       83           83 <NA>    <NA>     16    NA     NA    0.269        NA
       84           84 <NA>    <NA>     17    NA     NA    0.241        NA
       85           85 <NA>    <NA>     18    NA     NA   -0.545        NA
       86           86 <NA>    <NA>     19    NA     NA   -0.237        NA
       87           87 <NA>    <NA>     20    NA     NA   -0.585        NA
       88           88 <NA>    <NA>     21    NA     NA    0.301        NA
       89           89 <NA>    <NA>     22    NA     NA    0.219        NA
       90           90 <NA>    <NA>     23    NA     NA   -0.223        NA
       91           91 <NA>    <NA>     24    NA     NA   -0.514        NA
       92           92 <NA>    <NA>     25    NA     NA    0.157        NA
       93           93 <NA>    <NA>     26    NA     NA   -0.540        NA
       94           94 <NA>    <NA>     27    NA     NA   -0.196        NA
       95           95 <NA>    <NA>     28    NA     NA    0.201        NA
       96           96 <NA>    <NA>     29    NA     NA    0.372        NA
       97           97 <NA>    <NA>     30    NA     NA   -0.0716       NA
       98           98 <NA>    <NA>     NA    NA     NA   -0.916        NA
       99           99 <NA>    <NA>     NA    NA     NA    2.25         NA
      100          100 <NA>    <NA>     NA    NA     NA    3            NA
      101          101 <NA>    <NA>      1     1     NA   -1.61         NA
      102          102 <NA>    <NA>      1     2     NA   -1.61         NA
      103          103 <NA>    <NA>      1     3     NA   -1.61         NA
      104          104 <NA>    <NA>      1     4     NA   -1.61         NA
      105          105 <NA>    <NA>      1     5     NA   -1.61         NA
      106          106 <NA>    <NA>      1     6     NA   -1.61         NA
      107          107 <NA>    <NA>      1     7     NA   -1.61         NA
      108          108 <NA>    <NA>      1     8     NA   -1.61         NA
      109          109 <NA>    <NA>      1     9     NA   -1.61         NA
      110          110 <NA>    <NA>      1    10     NA   -1.61         NA
      111          111 <NA>    <NA>      1    11     NA   -1.61         NA
      112          112 <NA>    <NA>      1    12     NA   -1.61         NA
      113          113 <NA>    <NA>      2     1     NA   -1.61         NA
      114          114 <NA>    <NA>      2     2     NA   -1.61         NA
      115          115 <NA>    <NA>      2     3     NA   -1.61         NA
      116          116 <NA>    <NA>      2     4     NA   -1.61         NA
      117          117 <NA>    <NA>      2     5     NA   -1.61         NA
      118          118 <NA>    <NA>      2     6     NA   -1.61         NA
      119          119 <NA>    <NA>      2     7     NA   -1.61         NA
      120          120 <NA>    <NA>      2     8     NA   -1.61         NA
      121          121 <NA>    <NA>      2     9     NA   -1.61         NA
      122          122 <NA>    <NA>      2    10     NA   -1.61         NA
      123          123 <NA>    <NA>      2    11     NA   -1.61         NA
      124          124 <NA>    <NA>      2    12     NA   -1.61         NA
      125          125 <NA>    <NA>      3     1     NA   -1.61         NA
      126          126 <NA>    <NA>      3     2     NA   -1.61         NA
      127          127 <NA>    <NA>      3     3     NA   -1.61         NA
      128          128 <NA>    <NA>      3     4     NA   -1.61         NA
      129          129 <NA>    <NA>      3     5     NA   -1.61         NA
      130          130 <NA>    <NA>      3     6     NA   -1.61         NA
      131          131 <NA>    <NA>      3     7     NA   -1.61         NA
      132          132 <NA>    <NA>      3     8     NA   -1.61         NA
      133          133 <NA>    <NA>      3     9     NA   -1.61         NA
      134          134 <NA>    <NA>      3    10     NA   -1.61         NA
      135          135 <NA>    <NA>      3    11     NA   -1.61         NA
      136          136 <NA>    <NA>      3    12     NA   -1.61         NA
      137          137 <NA>    <NA>      4     1     NA   -1.61         NA
      138          138 <NA>    <NA>      4     2     NA   -1.61         NA
      139          139 <NA>    <NA>      4     3     NA   -1.61         NA
      140          140 <NA>    <NA>      4     4     NA   -1.61         NA
      141          141 <NA>    <NA>      4     5     NA   -1.61         NA
      142          142 <NA>    <NA>      4     6     NA   -1.61         NA
      143          143 <NA>    <NA>      4     7     NA   -1.61         NA
      144          144 <NA>    <NA>      4     8     NA   -1.61         NA
      145          145 <NA>    <NA>      4     9     NA   -1.61         NA
      146          146 <NA>    <NA>      4    10     NA   -1.61         NA
      147          147 <NA>    <NA>      4    11     NA   -1.61         NA
      148          148 <NA>    <NA>      4    12     NA   -1.61         NA
      149          149 <NA>    <NA>      5     1     NA   -1.61         NA
      150          150 <NA>    <NA>      5     2     NA   -1.61         NA
      151          151 <NA>    <NA>      5     3     NA   -1.61         NA
      152          152 <NA>    <NA>      5     4     NA   -1.61         NA
      153          153 <NA>    <NA>      5     5     NA   -1.61         NA
      154          154 <NA>    <NA>      5     6     NA   -1.61         NA
      155          155 <NA>    <NA>      5     7     NA   -1.61         NA
      156          156 <NA>    <NA>      5     8     NA   -1.61         NA
      157          157 <NA>    <NA>      5     9     NA   -1.61         NA
      158          158 <NA>    <NA>      5    10     NA   -1.61         NA
      159          159 <NA>    <NA>      5    11     NA   -1.61         NA
      160          160 <NA>    <NA>      5    12     NA   -1.61         NA
      161          161 <NA>    <NA>      6     1     NA   -1.61         NA
      162          162 <NA>    <NA>      6     2     NA   -1.61         NA
      163          163 <NA>    <NA>      6     3     NA   -1.61         NA
      164          164 <NA>    <NA>      6     4     NA   -1.61         NA
      165          165 <NA>    <NA>      6     5     NA   -1.61         NA
      166          166 <NA>    <NA>      6     6     NA   -1.61         NA
      167          167 <NA>    <NA>      6     7     NA   -1.61         NA
      168          168 <NA>    <NA>      6     8     NA   -1.61         NA
      169          169 <NA>    <NA>      6     9     NA   -1.61         NA
      170          170 <NA>    <NA>      6    10     NA   -1.61         NA
      171          171 <NA>    <NA>      6    11     NA   -1.61         NA
      172          172 <NA>    <NA>      6    12     NA   -1.61         NA
      173          173 <NA>    <NA>      7     1     NA   -1.61         NA
      174          174 <NA>    <NA>      7     2     NA   -1.61         NA
      175          175 <NA>    <NA>      7     3     NA   -1.61         NA
      176          176 <NA>    <NA>      7     4     NA   -1.61         NA
      177          177 <NA>    <NA>      7     5     NA   -1.61         NA
      178          178 <NA>    <NA>      7     6     NA   -1.61         NA
      179          179 <NA>    <NA>      7     7     NA   -1.61         NA
      180          180 <NA>    <NA>      7     8     NA   -1.61         NA
      181          181 <NA>    <NA>      7     9     NA   -1.61         NA
      182          182 <NA>    <NA>      7    10     NA   -1.61         NA
      183          183 <NA>    <NA>      7    11     NA   -1.61         NA
      184          184 <NA>    <NA>      7    12     NA   -1.61         NA
      185          185 <NA>    <NA>      8     1     NA   -1.61         NA
      186          186 <NA>    <NA>      8     2     NA   -1.61         NA
      187          187 <NA>    <NA>      8     3     NA   -1.61         NA
      188          188 <NA>    <NA>      8     4     NA   -1.61         NA
      189          189 <NA>    <NA>      8     5     NA   -1.61         NA
      190          190 <NA>    <NA>      8     6     NA   -1.61         NA
      191          191 <NA>    <NA>      8     7     NA   -1.61         NA
      192          192 <NA>    <NA>      8     8     NA   -1.61         NA
      193          193 <NA>    <NA>      8     9     NA   -1.61         NA
      194          194 <NA>    <NA>      8    10     NA   -1.61         NA
      195          195 <NA>    <NA>      8    11     NA   -1.61         NA
      196          196 <NA>    <NA>      8    12     NA   -1.61         NA
      197          197 <NA>    <NA>      9     1     NA   -1.61         NA
      198          198 <NA>    <NA>      9     2     NA   -1.61         NA
      199          199 <NA>    <NA>      9     3     NA   -1.61         NA
      200          200 <NA>    <NA>      9     4     NA   -1.61         NA
      201          201 <NA>    <NA>      9     5     NA   -1.61         NA
      202          202 <NA>    <NA>      9     6     NA   -1.61         NA
      203          203 <NA>    <NA>      9     7     NA   -1.61         NA
      204          204 <NA>    <NA>      9     8     NA   -1.61         NA
      205          205 <NA>    <NA>      9     9     NA   -1.61         NA
      206          206 <NA>    <NA>      9    10     NA   -1.61         NA
      207          207 <NA>    <NA>      9    11     NA   -1.61         NA
      208          208 <NA>    <NA>      9    12     NA   -1.61         NA
      209          209 <NA>    <NA>     10     1     NA   -1.61         NA
      210          210 <NA>    <NA>     10     2     NA   -1.61         NA
      211          211 <NA>    <NA>     10     3     NA   -1.61         NA
      212          212 <NA>    <NA>     10     4     NA   -1.61         NA
      213          213 <NA>    <NA>     10     5     NA   -1.61         NA
      214          214 <NA>    <NA>     10     6     NA   -1.61         NA
      215          215 <NA>    <NA>     10     7     NA   -1.61         NA
      216          216 <NA>    <NA>     10     8     NA   -1.61         NA
      217          217 <NA>    <NA>     10     9     NA   -1.61         NA
      218          218 <NA>    <NA>     10    10     NA   -1.61         NA
      219          219 <NA>    <NA>     10    11     NA   -1.61         NA
      220          220 <NA>    <NA>     10    12     NA   -1.61         NA
      221          221 <NA>    <NA>     11     1     NA   -1.61         NA
      222          222 <NA>    <NA>     11     2     NA   -1.61         NA
      223          223 <NA>    <NA>     11     3     NA   -1.61         NA
      224          224 <NA>    <NA>     11     4     NA   -1.61         NA
      225          225 <NA>    <NA>     11     5     NA   -1.61         NA
      226          226 <NA>    <NA>     11     6     NA   -1.61         NA
      227          227 <NA>    <NA>     11     7     NA   -1.61         NA
      228          228 <NA>    <NA>     11     8     NA   -1.61         NA
      229          229 <NA>    <NA>     11     9     NA   -1.61         NA
      230          230 <NA>    <NA>     11    10     NA   -1.61         NA
      231          231 <NA>    <NA>     11    11     NA   -1.61         NA
      232          232 <NA>    <NA>     11    12     NA   -1.61         NA
      233          233 <NA>    <NA>     12     1     NA   -1.61         NA
      234          234 <NA>    <NA>     12     2     NA   -1.61         NA
      235          235 <NA>    <NA>     12     3     NA   -1.61         NA
      236          236 <NA>    <NA>     12     4     NA   -1.61         NA
      237          237 <NA>    <NA>     12     5     NA   -1.61         NA
      238          238 <NA>    <NA>     12     6     NA   -1.61         NA
      239          239 <NA>    <NA>     12     7     NA   -1.61         NA
      240          240 <NA>    <NA>     12     8     NA   -1.61         NA
      241          241 <NA>    <NA>     12     9     NA   -1.61         NA
      242          242 <NA>    <NA>     12    10     NA   -1.61         NA
      243          243 <NA>    <NA>     12    11     NA   -1.61         NA
      244          244 <NA>    <NA>     12    12     NA   -1.61         NA
      245          245 <NA>    <NA>     13     1     NA   -1.61         NA
      246          246 <NA>    <NA>     13     2     NA   -1.61         NA
      247          247 <NA>    <NA>     13     3     NA   -1.61         NA
      248          248 <NA>    <NA>     13     4     NA   -1.61         NA
      249          249 <NA>    <NA>     13     5     NA   -1.61         NA
      250          250 <NA>    <NA>     13     6     NA   -1.61         NA
      251          251 <NA>    <NA>     13     7     NA   -1.61         NA
      252          252 <NA>    <NA>     13     8     NA   -1.61         NA
      253          253 <NA>    <NA>     13     9     NA   -1.61         NA
      254          254 <NA>    <NA>     13    10     NA   -1.61         NA
      255          255 <NA>    <NA>     13    11     NA   -1.61         NA
      256          256 <NA>    <NA>     13    12     NA   -1.61         NA
      257          257 <NA>    <NA>     14     1     NA   -1.61         NA
      258          258 <NA>    <NA>     14     2     NA   -1.61         NA
      259          259 <NA>    <NA>     14     3     NA   -1.61         NA
      260          260 <NA>    <NA>     14     4     NA   -1.61         NA
      261          261 <NA>    <NA>     14     5     NA   -1.61         NA
      262          262 <NA>    <NA>     14     6     NA   -1.61         NA
      263          263 <NA>    <NA>     14     7     NA   -1.61         NA
      264          264 <NA>    <NA>     14     8     NA   -1.61         NA
      265          265 <NA>    <NA>     14     9     NA   -1.61         NA
      266          266 <NA>    <NA>     14    10     NA   -1.61         NA
      267          267 <NA>    <NA>     14    11     NA   -1.61         NA
      268          268 <NA>    <NA>     14    12     NA   -1.61         NA
      269          269 <NA>    <NA>     15     1     NA   -1.61         NA
      270          270 <NA>    <NA>     15     2     NA   -1.61         NA
      271          271 <NA>    <NA>     15     3     NA   -1.61         NA
      272          272 <NA>    <NA>     15     4     NA   -1.61         NA
      273          273 <NA>    <NA>     15     5     NA   -1.61         NA
      274          274 <NA>    <NA>     15     6     NA   -1.61         NA
      275          275 <NA>    <NA>     15     7     NA   -1.61         NA
      276          276 <NA>    <NA>     15     8     NA   -1.61         NA
      277          277 <NA>    <NA>     15     9     NA   -1.61         NA
      278          278 <NA>    <NA>     15    10     NA   -1.61         NA
      279          279 <NA>    <NA>     15    11     NA   -1.61         NA
      280          280 <NA>    <NA>     15    12     NA   -1.61         NA
      281          281 <NA>    <NA>     16     1     NA   -1.61         NA
      282          282 <NA>    <NA>     16     2     NA   -1.61         NA
      283          283 <NA>    <NA>     16     3     NA   -1.61         NA
      284          284 <NA>    <NA>     16     4     NA   -1.61         NA
      285          285 <NA>    <NA>     16     5     NA   -1.61         NA
      286          286 <NA>    <NA>     16     6     NA   -1.61         NA
      287          287 <NA>    <NA>     16     7     NA   -1.61         NA
      288          288 <NA>    <NA>     16     8     NA   -1.61         NA
      289          289 <NA>    <NA>     16     9     NA   -1.61         NA
      290          290 <NA>    <NA>     16    10     NA   -1.61         NA
      291          291 <NA>    <NA>     16    11     NA   -1.61         NA
      292          292 <NA>    <NA>     16    12     NA   -1.61         NA
      293          293 <NA>    <NA>     17     1     NA   -1.61         NA
      294          294 <NA>    <NA>     17     2     NA   -1.61         NA
      295          295 <NA>    <NA>     17     3     NA   -1.61         NA
      296          296 <NA>    <NA>     17     4     NA   -1.61         NA
      297          297 <NA>    <NA>     17     5     NA   -1.61         NA
      298          298 <NA>    <NA>     17     6     NA   -1.61         NA
      299          299 <NA>    <NA>     17     7     NA   -1.61         NA
      300          300 <NA>    <NA>     17     8     NA   -1.61         NA
      301          301 <NA>    <NA>     17     9     NA   -1.61         NA
      302          302 <NA>    <NA>     17    10     NA   -1.61         NA
      303          303 <NA>    <NA>     17    11     NA   -1.61         NA
      304          304 <NA>    <NA>     17    12     NA   -1.61         NA
      305          305 <NA>    <NA>     18     1     NA   -1.61         NA
      306          306 <NA>    <NA>     18     2     NA   -1.61         NA
      307          307 <NA>    <NA>     18     3     NA   -1.61         NA
      308          308 <NA>    <NA>     18     4     NA   -1.61         NA
      309          309 <NA>    <NA>     18     5     NA   -1.61         NA
      310          310 <NA>    <NA>     18     6     NA   -1.61         NA
      311          311 <NA>    <NA>     18     7     NA   -1.61         NA
      312          312 <NA>    <NA>     18     8     NA   -1.61         NA
      313          313 <NA>    <NA>     18     9     NA   -1.61         NA
      314          314 <NA>    <NA>     18    10     NA   -1.61         NA
      315          315 <NA>    <NA>     18    11     NA   -1.61         NA
      316          316 <NA>    <NA>     18    12     NA   -1.61         NA
      317          317 <NA>    <NA>     19     1     NA   -1.61         NA
      318          318 <NA>    <NA>     19     2     NA   -1.61         NA
      319          319 <NA>    <NA>     19     3     NA   -1.61         NA
      320          320 <NA>    <NA>     19     4     NA   -1.61         NA
          estimation_type distribution input_type  lpdf log_sd
          <chr>           <chr>        <chr>      <dbl>  <dbl>
        1 fixed_effects   <NA>         <NA>       NA     NA
        2 fixed_effects   <NA>         <NA>       NA     NA
        3 fixed_effects   <NA>         <NA>       NA     NA
        4 fixed_effects   <NA>         <NA>       NA     NA
        5 constant        <NA>         <NA>       NA     NA
        6 fixed_effects   <NA>         <NA>       NA     NA
        7 fixed_effects   <NA>         <NA>       NA     NA
        8 fixed_effects   <NA>         <NA>       NA     NA
        9 fixed_effects   <NA>         <NA>       NA     NA
       10 fixed_effects   <NA>         <NA>       NA     NA
       11 fixed_effects   <NA>         <NA>       NA     NA
       12 fixed_effects   <NA>         <NA>       NA     NA
       13 fixed_effects   <NA>         <NA>       NA     NA
       14 fixed_effects   <NA>         <NA>       NA     NA
       15 fixed_effects   <NA>         <NA>       NA     NA
       16 fixed_effects   <NA>         <NA>       NA     NA
       17 fixed_effects   <NA>         <NA>       NA     NA
       18 fixed_effects   <NA>         <NA>       NA     NA
       19 fixed_effects   <NA>         <NA>       NA     NA
       20 fixed_effects   <NA>         <NA>       NA     NA
       21 fixed_effects   <NA>         <NA>       NA     NA
       22 fixed_effects   <NA>         <NA>       NA     NA
       23 fixed_effects   <NA>         <NA>       NA     NA
       24 fixed_effects   <NA>         <NA>       NA     NA
       25 fixed_effects   <NA>         <NA>       NA     NA
       26 fixed_effects   <NA>         <NA>       NA     NA
       27 fixed_effects   <NA>         <NA>       NA     NA
       28 fixed_effects   <NA>         <NA>       NA     NA
       29 fixed_effects   <NA>         <NA>       NA     NA
       30 fixed_effects   <NA>         <NA>       NA     NA
       31 fixed_effects   <NA>         <NA>       NA     NA
       32 fixed_effects   <NA>         <NA>       NA     NA
       33 fixed_effects   <NA>         <NA>       NA     NA
       34 fixed_effects   <NA>         <NA>       NA     NA
       35 fixed_effects   <NA>         <NA>       NA     NA
       36 fixed_effects   <NA>         <NA>       NA     NA
       37 constant        <NA>         <NA>       NA     NA
       38 constant        <NA>         <NA>       NA     NA
       39 constant        <NA>         <NA>       NA     NA
       40 constant        <NA>         <NA>       NA     NA
       41 constant        <NA>         <NA>       NA     NA
       42 constant        <NA>         <NA>       NA     NA
       43 constant        <NA>         <NA>       NA     NA
       44 constant        <NA>         <NA>       NA     NA
       45 constant        <NA>         <NA>       NA     NA
       46 constant        <NA>         <NA>       NA     NA
       47 constant        <NA>         <NA>       NA     NA
       48 constant        <NA>         <NA>       NA     NA
       49 constant        <NA>         <NA>       NA     NA
       50 constant        <NA>         <NA>       NA     NA
       51 constant        <NA>         <NA>       NA     NA
       52 constant        <NA>         <NA>       NA     NA
       53 constant        <NA>         <NA>       NA     NA
       54 constant        <NA>         <NA>       NA     NA
       55 constant        <NA>         <NA>       NA     NA
       56 constant        <NA>         <NA>       NA     NA
       57 constant        <NA>         <NA>       NA     NA
       58 constant        <NA>         <NA>       NA     NA
       59 constant        <NA>         <NA>       NA     NA
       60 constant        <NA>         <NA>       NA     NA
       61 constant        <NA>         <NA>       NA     NA
       62 constant        <NA>         <NA>       NA     NA
       63 constant        <NA>         <NA>       NA     NA
       64 constant        <NA>         <NA>       NA     NA
       65 constant        <NA>         <NA>       NA     NA
       66 constant        <NA>         <NA>       NA     NA
       67 fixed_effects   <NA>         <NA>       NA     NA
       68 constant        <NA>         <NA>       NA     NA
       69 random_effects  <NA>         <NA>       -8.15  -1.13
       70 random_effects  <NA>         <NA>       -8.15  -1.13
       71 random_effects  <NA>         <NA>       -8.15  -1.13
       72 random_effects  <NA>         <NA>       -8.15  -1.13
       73 random_effects  <NA>         <NA>       -8.15  -1.13
       74 random_effects  <NA>         <NA>       -8.15  -1.13
       75 random_effects  <NA>         <NA>       -8.15  -1.13
       76 random_effects  <NA>         <NA>       -8.15  -1.13
       77 random_effects  <NA>         <NA>       -8.15  -1.13
       78 random_effects  <NA>         <NA>       -8.15  -1.13
       79 random_effects  <NA>         <NA>       -8.15  -1.13
       80 random_effects  <NA>         <NA>       -8.15  -1.13
       81 random_effects  <NA>         <NA>       -8.15  -1.13
       82 random_effects  <NA>         <NA>       -8.15  -1.13
       83 random_effects  <NA>         <NA>       -8.15  -1.13
       84 random_effects  <NA>         <NA>       -8.15  -1.13
       85 random_effects  <NA>         <NA>       -8.15  -1.13
       86 random_effects  <NA>         <NA>       -8.15  -1.13
       87 random_effects  <NA>         <NA>       -8.15  -1.13
       88 random_effects  <NA>         <NA>       -8.15  -1.13
       89 random_effects  <NA>         <NA>       -8.15  -1.13
       90 random_effects  <NA>         <NA>       -8.15  -1.13
       91 random_effects  <NA>         <NA>       -8.15  -1.13
       92 random_effects  <NA>         <NA>       -8.15  -1.13
       93 random_effects  <NA>         <NA>       -8.15  -1.13
       94 random_effects  <NA>         <NA>       -8.15  -1.13
       95 random_effects  <NA>         <NA>       -8.15  -1.13
       96 random_effects  <NA>         <NA>       -8.15  -1.13
       97 random_effects  <NA>         <NA>       -8.15  -1.13
       98 fixed_effects   normal       <NA>       NA     NA
       99 constant        <NA>         <NA>       NA     NA
      100 constant        <NA>         <NA>       NA     NA
      101 constant        <NA>         <NA>       NA     NA
      102 constant        <NA>         <NA>       NA     NA
      103 constant        <NA>         <NA>       NA     NA
      104 constant        <NA>         <NA>       NA     NA
      105 constant        <NA>         <NA>       NA     NA
      106 constant        <NA>         <NA>       NA     NA
      107 constant        <NA>         <NA>       NA     NA
      108 constant        <NA>         <NA>       NA     NA
      109 constant        <NA>         <NA>       NA     NA
      110 constant        <NA>         <NA>       NA     NA
      111 constant        <NA>         <NA>       NA     NA
      112 constant        <NA>         <NA>       NA     NA
      113 constant        <NA>         <NA>       NA     NA
      114 constant        <NA>         <NA>       NA     NA
      115 constant        <NA>         <NA>       NA     NA
      116 constant        <NA>         <NA>       NA     NA
      117 constant        <NA>         <NA>       NA     NA
      118 constant        <NA>         <NA>       NA     NA
      119 constant        <NA>         <NA>       NA     NA
      120 constant        <NA>         <NA>       NA     NA
      121 constant        <NA>         <NA>       NA     NA
      122 constant        <NA>         <NA>       NA     NA
      123 constant        <NA>         <NA>       NA     NA
      124 constant        <NA>         <NA>       NA     NA
      125 constant        <NA>         <NA>       NA     NA
      126 constant        <NA>         <NA>       NA     NA
      127 constant        <NA>         <NA>       NA     NA
      128 constant        <NA>         <NA>       NA     NA
      129 constant        <NA>         <NA>       NA     NA
      130 constant        <NA>         <NA>       NA     NA
      131 constant        <NA>         <NA>       NA     NA
      132 constant        <NA>         <NA>       NA     NA
      133 constant        <NA>         <NA>       NA     NA
      134 constant        <NA>         <NA>       NA     NA
      135 constant        <NA>         <NA>       NA     NA
      136 constant        <NA>         <NA>       NA     NA
      137 constant        <NA>         <NA>       NA     NA
      138 constant        <NA>         <NA>       NA     NA
      139 constant        <NA>         <NA>       NA     NA
      140 constant        <NA>         <NA>       NA     NA
      141 constant        <NA>         <NA>       NA     NA
      142 constant        <NA>         <NA>       NA     NA
      143 constant        <NA>         <NA>       NA     NA
      144 constant        <NA>         <NA>       NA     NA
      145 constant        <NA>         <NA>       NA     NA
      146 constant        <NA>         <NA>       NA     NA
      147 constant        <NA>         <NA>       NA     NA
      148 constant        <NA>         <NA>       NA     NA
      149 constant        <NA>         <NA>       NA     NA
      150 constant        <NA>         <NA>       NA     NA
      151 constant        <NA>         <NA>       NA     NA
      152 constant        <NA>         <NA>       NA     NA
      153 constant        <NA>         <NA>       NA     NA
      154 constant        <NA>         <NA>       NA     NA
      155 constant        <NA>         <NA>       NA     NA
      156 constant        <NA>         <NA>       NA     NA
      157 constant        <NA>         <NA>       NA     NA
      158 constant        <NA>         <NA>       NA     NA
      159 constant        <NA>         <NA>       NA     NA
      160 constant        <NA>         <NA>       NA     NA
      161 constant        <NA>         <NA>       NA     NA
      162 constant        <NA>         <NA>       NA     NA
      163 constant        <NA>         <NA>       NA     NA
      164 constant        <NA>         <NA>       NA     NA
      165 constant        <NA>         <NA>       NA     NA
      166 constant        <NA>         <NA>       NA     NA
      167 constant        <NA>         <NA>       NA     NA
      168 constant        <NA>         <NA>       NA     NA
      169 constant        <NA>         <NA>       NA     NA
      170 constant        <NA>         <NA>       NA     NA
      171 constant        <NA>         <NA>       NA     NA
      172 constant        <NA>         <NA>       NA     NA
      173 constant        <NA>         <NA>       NA     NA
      174 constant        <NA>         <NA>       NA     NA
      175 constant        <NA>         <NA>       NA     NA
      176 constant        <NA>         <NA>       NA     NA
      177 constant        <NA>         <NA>       NA     NA
      178 constant        <NA>         <NA>       NA     NA
      179 constant        <NA>         <NA>       NA     NA
      180 constant        <NA>         <NA>       NA     NA
      181 constant        <NA>         <NA>       NA     NA
      182 constant        <NA>         <NA>       NA     NA
      183 constant        <NA>         <NA>       NA     NA
      184 constant        <NA>         <NA>       NA     NA
      185 constant        <NA>         <NA>       NA     NA
      186 constant        <NA>         <NA>       NA     NA
      187 constant        <NA>         <NA>       NA     NA
      188 constant        <NA>         <NA>       NA     NA
      189 constant        <NA>         <NA>       NA     NA
      190 constant        <NA>         <NA>       NA     NA
      191 constant        <NA>         <NA>       NA     NA
      192 constant        <NA>         <NA>       NA     NA
      193 constant        <NA>         <NA>       NA     NA
      194 constant        <NA>         <NA>       NA     NA
      195 constant        <NA>         <NA>       NA     NA
      196 constant        <NA>         <NA>       NA     NA
      197 constant        <NA>         <NA>       NA     NA
      198 constant        <NA>         <NA>       NA     NA
      199 constant        <NA>         <NA>       NA     NA
      200 constant        <NA>         <NA>       NA     NA
      201 constant        <NA>         <NA>       NA     NA
      202 constant        <NA>         <NA>       NA     NA
      203 constant        <NA>         <NA>       NA     NA
      204 constant        <NA>         <NA>       NA     NA
      205 constant        <NA>         <NA>       NA     NA
      206 constant        <NA>         <NA>       NA     NA
      207 constant        <NA>         <NA>       NA     NA
      208 constant        <NA>         <NA>       NA     NA
      209 constant        <NA>         <NA>       NA     NA
      210 constant        <NA>         <NA>       NA     NA
      211 constant        <NA>         <NA>       NA     NA
      212 constant        <NA>         <NA>       NA     NA
      213 constant        <NA>         <NA>       NA     NA
      214 constant        <NA>         <NA>       NA     NA
      215 constant        <NA>         <NA>       NA     NA
      216 constant        <NA>         <NA>       NA     NA
      217 constant        <NA>         <NA>       NA     NA
      218 constant        <NA>         <NA>       NA     NA
      219 constant        <NA>         <NA>       NA     NA
      220 constant        <NA>         <NA>       NA     NA
      221 constant        <NA>         <NA>       NA     NA
      222 constant        <NA>         <NA>       NA     NA
      223 constant        <NA>         <NA>       NA     NA
      224 constant        <NA>         <NA>       NA     NA
      225 constant        <NA>         <NA>       NA     NA
      226 constant        <NA>         <NA>       NA     NA
      227 constant        <NA>         <NA>       NA     NA
      228 constant        <NA>         <NA>       NA     NA
      229 constant        <NA>         <NA>       NA     NA
      230 constant        <NA>         <NA>       NA     NA
      231 constant        <NA>         <NA>       NA     NA
      232 constant        <NA>         <NA>       NA     NA
      233 constant        <NA>         <NA>       NA     NA
      234 constant        <NA>         <NA>       NA     NA
      235 constant        <NA>         <NA>       NA     NA
      236 constant        <NA>         <NA>       NA     NA
      237 constant        <NA>         <NA>       NA     NA
      238 constant        <NA>         <NA>       NA     NA
      239 constant        <NA>         <NA>       NA     NA
      240 constant        <NA>         <NA>       NA     NA
      241 constant        <NA>         <NA>       NA     NA
      242 constant        <NA>         <NA>       NA     NA
      243 constant        <NA>         <NA>       NA     NA
      244 constant        <NA>         <NA>       NA     NA
      245 constant        <NA>         <NA>       NA     NA
      246 constant        <NA>         <NA>       NA     NA
      247 constant        <NA>         <NA>       NA     NA
      248 constant        <NA>         <NA>       NA     NA
      249 constant        <NA>         <NA>       NA     NA
      250 constant        <NA>         <NA>       NA     NA
      251 constant        <NA>         <NA>       NA     NA
      252 constant        <NA>         <NA>       NA     NA
      253 constant        <NA>         <NA>       NA     NA
      254 constant        <NA>         <NA>       NA     NA
      255 constant        <NA>         <NA>       NA     NA
      256 constant        <NA>         <NA>       NA     NA
      257 constant        <NA>         <NA>       NA     NA
      258 constant        <NA>         <NA>       NA     NA
      259 constant        <NA>         <NA>       NA     NA
      260 constant        <NA>         <NA>       NA     NA
      261 constant        <NA>         <NA>       NA     NA
      262 constant        <NA>         <NA>       NA     NA
      263 constant        <NA>         <NA>       NA     NA
      264 constant        <NA>         <NA>       NA     NA
      265 constant        <NA>         <NA>       NA     NA
      266 constant        <NA>         <NA>       NA     NA
      267 constant        <NA>         <NA>       NA     NA
      268 constant        <NA>         <NA>       NA     NA
      269 constant        <NA>         <NA>       NA     NA
      270 constant        <NA>         <NA>       NA     NA
      271 constant        <NA>         <NA>       NA     NA
      272 constant        <NA>         <NA>       NA     NA
      273 constant        <NA>         <NA>       NA     NA
      274 constant        <NA>         <NA>       NA     NA
      275 constant        <NA>         <NA>       NA     NA
      276 constant        <NA>         <NA>       NA     NA
      277 constant        <NA>         <NA>       NA     NA
      278 constant        <NA>         <NA>       NA     NA
      279 constant        <NA>         <NA>       NA     NA
      280 constant        <NA>         <NA>       NA     NA
      281 constant        <NA>         <NA>       NA     NA
      282 constant        <NA>         <NA>       NA     NA
      283 constant        <NA>         <NA>       NA     NA
      284 constant        <NA>         <NA>       NA     NA
      285 constant        <NA>         <NA>       NA     NA
      286 constant        <NA>         <NA>       NA     NA
      287 constant        <NA>         <NA>       NA     NA
      288 constant        <NA>         <NA>       NA     NA
      289 constant        <NA>         <NA>       NA     NA
      290 constant        <NA>         <NA>       NA     NA
      291 constant        <NA>         <NA>       NA     NA
      292 constant        <NA>         <NA>       NA     NA
      293 constant        <NA>         <NA>       NA     NA
      294 constant        <NA>         <NA>       NA     NA
      295 constant        <NA>         <NA>       NA     NA
      296 constant        <NA>         <NA>       NA     NA
      297 constant        <NA>         <NA>       NA     NA
      298 constant        <NA>         <NA>       NA     NA
      299 constant        <NA>         <NA>       NA     NA
      300 constant        <NA>         <NA>       NA     NA
      301 constant        <NA>         <NA>       NA     NA
      302 constant        <NA>         <NA>       NA     NA
      303 constant        <NA>         <NA>       NA     NA
      304 constant        <NA>         <NA>       NA     NA
      305 constant        <NA>         <NA>       NA     NA
      306 constant        <NA>         <NA>       NA     NA
      307 constant        <NA>         <NA>       NA     NA
      308 constant        <NA>         <NA>       NA     NA
      309 constant        <NA>         <NA>       NA     NA
      310 constant        <NA>         <NA>       NA     NA
      311 constant        <NA>         <NA>       NA     NA
      312 constant        <NA>         <NA>       NA     NA
      313 constant        <NA>         <NA>       NA     NA
      314 constant        <NA>         <NA>       NA     NA
      315 constant        <NA>         <NA>       NA     NA
      316 constant        <NA>         <NA>       NA     NA
      317 constant        <NA>         <NA>       NA     NA
      318 constant        <NA>         <NA>       NA     NA
      319 constant        <NA>         <NA>       NA     NA
      320 constant        <NA>         <NA>       NA     NA
      # i 13,647 more rows

