///|
fn svg_escape(s : String) -> String {
  let buf = StringBuilder()
  for i = 0; i < s.length(); i = i + 1 {
    let ch = s[i].to_int().unsafe_to_char()
    match ch {
      '&' => buf.write_string("&amp;")
      '<' => buf.write_string("&lt;")
      '>' => buf.write_string("&gt;")
      '"' => buf.write_string("&quot;")
      _ => buf.write_char(ch)
    }
  }
  buf.to_string()
}

///|
fn short_dec(s : String, max_len : Int32) -> String {
  if s.length() <= max_len {
    s
  } else {
    let head = s[0:max_len - 6].to_owned()
    let tail = s[s.length() - 4:].to_owned()
    "\{head}..\{tail}"
  }
}

///|
/// Render a native SVG diagram of the R1CS constraint network (wires and multiplication gates).
pub fn render_r1cs_svg(r1cs : R1cs, witness~ : Array[Fr]? = None) -> String {
  let max_gates = if r1cs.constraints.length() > 14 {
    14
  } else {
    r1cs.constraints.length()
  }
  let width = 820
  let header_h = 72
  let row_h = 34
  let height = header_h + max_gates * row_h + 64
  let buf = StringBuilder()

  buf.write_string(
    "<svg class=\"moon-zk-r1cs\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 \{width} \{height}\" width=\"\{width}\" height=\"\{height}\">",
  )
  buf.write_string(
    "<defs><linearGradient id=\"zkBg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#0b1220\"/><stop offset=\"100%\" stop-color=\"#131c31\"/></linearGradient></defs>",
  )
  buf.write_string(
    "<rect width=\"100%\" height=\"100%\" rx=\"12\" fill=\"url(#zkBg)\"/>",
  )

  // Title and metadata badges
  buf.write_string(
    "<text x=\"24\" y=\"32\" fill=\"#f8fafc\" font-family=\"ui-monospace,SFMono-Regular,Menlo,monospace\" font-size=\"16\" font-weight=\"700\">R1CS Circuit: \{svg_escape(r1cs.name)}</text>",
  )
  buf.write_string(
    "<text x=\"24\" y=\"54\" fill=\"#94a3b8\" font-family=\"ui-monospace,SFMono-Regular,Menlo,monospace\" font-size=\"12\">wires=\{r1cs.num_wires} (public=\{r1cs.num_public}, private=\{r1cs.num_wires - r1cs.num_public - 1}) | constraints=\{r1cs.constraints.length()}</text>",
  )

  // Column headers
  let col_y = header_h + 4
  buf.write_string(
    "<text x=\"24\" y=\"\{col_y}\" fill=\"#38bdf8\" font-family=\"ui-monospace,monospace\" font-size=\"11\" font-weight=\"700\">GATE</text>",
  )
  buf.write_string(
    "<text x=\"165\" y=\"\{col_y}\" fill=\"#a78bfa\" font-family=\"ui-monospace,monospace\" font-size=\"11\" font-weight=\"700\">A(w)</text>",
  )
  buf.write_string(
    "<text x=\"375\" y=\"\{col_y}\" fill=\"#f472b6\" font-family=\"ui-monospace,monospace\" font-size=\"11\" font-weight=\"700\">B(w)</text>",
  )
  buf.write_string(
    "<text x=\"585\" y=\"\{col_y}\" fill=\"#34d399\" font-family=\"ui-monospace,monospace\" font-size=\"11\" font-weight=\"700\">C(w)</text>",
  )
  buf.write_string(
    "<text x=\"755\" y=\"\{col_y}\" fill=\"#fbbf24\" font-family=\"ui-monospace,monospace\" font-size=\"11\" font-weight=\"700\">CHECK</text>",
  )

  // Track unique referenced wires using Map[Int, Bool] (v1.0.0-rc1 clean)
  let seen_wires : Map[Int32, Bool] = Map([])
  for i = 0; i < max_gates; i = i + 1 {
    let con = r1cs.constraints[i]
    for t in con.a.terms {
      seen_wires.set(t.0, true)
    }
    for t in con.b.terms {
      seen_wires.set(t.0, true)
    }
    for t in con.c.terms {
      seen_wires.set(t.0, true)
    }
    let y = header_h + 18 + i * row_h
    buf.write_string(
      "<rect x=\"18\" y=\"\{y}\" width=\"784\" height=\"28\" rx=\"6\" fill=\"#1e293b\" stroke=\"#334155\" stroke-width=\"1\"/>",
    )
    buf.write_string(
      "<text x=\"26\" y=\"\{y + 18}\" fill=\"#e2e8f0\" font-family=\"ui-monospace,monospace\" font-size=\"11\">#\{i} \{svg_escape(short_dec(con.label, 14))}</text>",
    )

    let (a_txt, b_txt, c_txt, ok_txt, ok_col) = match witness {
      Some(w) => {
        let av = con.a.eval(w)
        let bv = con.b.eval(w)
        let cv = con.c.eval(w)
        let ok = av.mul(bv) == cv
        (
          short_dec(av.to_decimal(), 18),
          short_dec(bv.to_decimal(), 18),
          short_dec(cv.to_decimal(), 18),
          if ok {
            "PASS"
          } else {
            "FAIL"
          },
          if ok {
            "#22c55e"
          } else {
            "#ef4444"
          },
        )
      }
      None =>
        (
          "\{con.a.terms.length()} terms",
          "\{con.b.terms.length()} terms",
          "\{con.c.terms.length()} terms",
          "R1CS",
          "#64748b",
        )
    }
    buf.write_string(
      "<text x=\"165\" y=\"\{y + 18}\" fill=\"#c4b5fd\" font-family=\"ui-monospace,monospace\" font-size=\"11\">\{svg_escape(a_txt)}</text>",
    )
    buf.write_string(
      "<text x=\"345\" y=\"\{y + 18}\" fill=\"#64748b\" font-family=\"ui-monospace,monospace\" font-size=\"12\">*</text>",
    )
    buf.write_string(
      "<text x=\"375\" y=\"\{y + 18}\" fill=\"#f9a8d4\" font-family=\"ui-monospace,monospace\" font-size=\"11\">\{svg_escape(b_txt)}</text>",
    )
    buf.write_string(
      "<text x=\"555\" y=\"\{y + 18}\" fill=\"#64748b\" font-family=\"ui-monospace,monospace\" font-size=\"12\">=</text>",
    )
    buf.write_string(
      "<text x=\"585\" y=\"\{y + 18}\" fill=\"#6ee7b7\" font-family=\"ui-monospace,monospace\" font-size=\"11\">\{svg_escape(c_txt)}</text>",
    )
    buf.write_string(
      "<rect x=\"745\" y=\"\{y + 5}\" width=\"48\" height=\"18\" rx=\"9\" fill=\"\{ok_col}\"/>",
    )
    buf.write_string(
      "<text x=\"769\" y=\"\{y + 18}\" text-anchor=\"middle\" fill=\"#0f172a\" font-family=\"ui-monospace,monospace\" font-size=\"10\" font-weight=\"700\">\{ok_txt}</text>",
    )
  }

  let foot_y = header_h + 26 + max_gates * row_h
  let extra = if r1cs.constraints.length() > max_gates {
    " (+ \{r1cs.constraints.length() - max_gates} more gates)"
  } else {
    ""
  }
  buf.write_string(
    "<text x=\"24\" y=\"\{foot_y}\" fill=\"#94a3b8\" font-family=\"ui-monospace,monospace\" font-size=\"11\">active wires shown=\{seen_wires.length()}\{extra} | BN254 F_r</text>",
  )
  buf.write_string("</svg>")
  buf.to_string()
}

///|
/// Render a native SVG summary of the 4-term Groth16 Optimal Ate Pairing check.
pub fn render_pairing_svg(
  circuit_name : String,
  num_constraints : Int32,
  num_wires : Int32,
  num_public : Int32,
  verified : Bool,
  proof : Proof,
) -> String {
  let status_text = if verified { "VERIFIED (PASS)" } else { "REJECTED (FAIL)" }
  let status_bg = if verified { "#14532d" } else { "#7f1d1d" }
  let status_fg = if verified { "#4ade80" } else { "#f87171" }
  let eq_sym = if verified { "= 1_GT" } else { "!= 1_GT" }
  let pa_short = short_dec(proof.a.x.to_decimal(), 20)
  let pb_short = short_dec(proof.b.x.c0.to_decimal(), 20)
  let pc_short = short_dec(proof.c.x.to_decimal(), 20)

  let buf = StringBuilder()
  buf.write_string(
    "<svg class=\"moon-zk-pairing\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 820 230\" width=\"820\" height=\"230\">",
  )
  buf.write_string(
    "<rect width=\"100%\" height=\"100%\" rx=\"12\" fill=\"#0f172a\" stroke=\"#1e293b\" stroke-width=\"2\"/>",
  )
  buf.write_string(
    "<text x=\"24\" y=\"34\" fill=\"#f8fafc\" font-family=\"ui-monospace,monospace\" font-size=\"16\" font-weight=\"700\">Groth16 BN254 Pairing Verification: \{svg_escape(circuit_name)}</text>",
  )
  buf.write_string(
    "<rect x=\"620\" y=\"14\" width=\"176\" height=\"30\" rx=\"15\" fill=\"\{status_bg}\" stroke=\"\{status_fg}\"/>",
  )
  buf.write_string(
    "<text x=\"708\" y=\"34\" text-anchor=\"middle\" fill=\"\{status_fg}\" font-family=\"ui-monospace,monospace\" font-size=\"12\" font-weight=\"700\">\{status_text}</text>",
  )

  // 4 pairing term boxes
  let terms : Array[(String, String, String)] = [
    ("e(-pi_a, pi_b)", "A.x=\{pa_short}", "#38bdf8"),
    ("e(alpha_1, beta_2)", "VK trusted term", "#a78bfa"),
    ("e(vk_x, gamma_2)", "public=\{num_public}", "#34d399"),
    ("e(pi_c, delta_2)", "C.x=\{pc_short}", "#f472b6"),
  ]
  for i = 0; i < 4; i = i + 1 {
    let x = 24 + i * 194
    let (title, sub, col) = terms[i]
    buf.write_string(
      "<rect x=\"\{x}\" y=\"64\" width=\"180\" height=\"76\" rx=\"8\" fill=\"#1e293b\" stroke=\"\{col}\" stroke-width=\"1.5\"/>",
    )
    buf.write_string(
      "<text x=\"\{x + 90}\" y=\"92\" text-anchor=\"middle\" fill=\"\{col}\" font-family=\"ui-monospace,monospace\" font-size=\"12\" font-weight=\"700\">\{title}</text>",
    )
    buf.write_string(
      "<text x=\"\{x + 90}\" y=\"118\" text-anchor=\"middle\" fill=\"#cbd5e1\" font-family=\"ui-monospace,monospace\" font-size=\"10\">\{svg_escape(sub)}</text>",
    )
  }

  buf.write_string(
    "<rect x=\"24\" y=\"158\" width=\"772\" height=\"50\" rx=\"8\" fill=\"#1e293b\"/>",
  )
  buf.write_string(
    "<text x=\"40\" y=\"180\" fill=\"#e2e8f0\" font-family=\"ui-monospace,monospace\" font-size=\"12\">Shared Final Exponentiation: prod_i e(P_i, Q_i) \{eq_sym}</text>",
  )
  buf.write_string(
    "<text x=\"40\" y=\"198\" fill=\"#94a3b8\" font-family=\"ui-monospace,monospace\" font-size=\"11\">R1CS: \{num_constraints} constraints, \{num_wires} wires | pi_b.x0=\{svg_escape(pb_short)}</text>",
  )
  buf.write_string("</svg>")
  buf.to_string()
}
