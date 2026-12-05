local ls = require("luasnip")
local extras = require("luasnip.extras")

local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local rep = extras.rep

local math_nodes = {
  displayed_equation = true,
  inline_formula = true,
  math_environment = true,
}

local function in_math()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  for offset = 0, 1 do
    local node = vim.treesitter.get_node({
      pos = { row - 1, math.max(col - offset, 0) },
      ignore_injections = false,
    })
    while node do
      if math_nodes[node:type()] then
        return true
      end
      node = node:parent()
    end
  end
  return false
end

local function outside_math()
  return not in_math()
end

local function math_context(trigger, name, opts)
  return vim.tbl_extend("force", {
    trig = trigger,
    name = name,
    condition = in_math,
    show_condition = in_math,
  }, opts or {})
end

local function auto(trigger, replacement, opts)
  local context = math_context(trigger, opts and opts.name or replacement, opts)
  context.name = context.name or trigger
  return s(context, type(replacement) == "table" and replacement or { t(replacement) })
end

local function manual(trigger, nodes, name, opts)
  return s(math_context(trigger, name, opts), nodes)
end

local function capture(index)
  return f(function(_, snip)
    return snip.captures[index]
  end)
end

local function regex_auto(trigger, nodes, name, priority)
  return s(math_context(trigger, name, {
    regTrig = true,
    wordTrig = false,
    priority = priority,
  }), nodes)
end

local function environment(trigger, environment_name)
  return auto(trigger, {
    t("\\begin{" .. environment_name .. "}"),
    t({ "", "" }),
    i(1),
    t({ "", "\\end{" .. environment_name .. "}" }),
  }, { name = environment_name .. " environment" })
end

local function build()
  local snippets = {
    manual("te", { t("\\text{"), i(1), t("}") }, "text"),
    manual("pder", {
      t("\\frac{ \\partial "),
      i(1, "y"),
      t(" }{ \\partial "),
      i(2, "x"),
      t(" } "),
      i(0),
    }, "partial derivative"),
  }

  local autosnippets = {
    s({ trig = "mk", name = "inline math", condition = outside_math }, {
      t("$"),
      i(1),
      t("$"),
    }),
    s({ trig = "dm", name = "display math", condition = outside_math }, {
      t({ "$$", "" }),
      i(1),
      t({ "", "$$" }),
    }),
    auto("beg", {
      t("\\begin{"),
      i(1),
      t({ "}", "" }),
      i(2),
      t({ "", "\\end{" }),
      rep(1),
      t("}"),
    }, { name = "begin environment" }),
    auto("text", { t("\\text{"), i(1), t("}") }, { name = "text" }),
    auto("bf", { t("\\mathbf{"), i(1), t("}") }, { name = "bold math" }),
    auto("sr", "^{2}", { name = "squared" }),
    auto("cb", "^{3}", { name = "cubed" }),
    auto("rd", { t("^{"), i(1), t("}"), i(0) }, { name = "power" }),
    auto("_", { t("_{"), i(1), t("}"), i(0) }, {
      name = "subscript",
      wordTrig = false,
    }),
    auto("sts", { t("_{\\text{"), i(1), t("}}") }, { name = "text subscript" }),
    auto("sq", { t("\\sqrt{ "), i(1), t(" }") }, { name = "square root" }),
    auto("//", {
      t("\\frac{"),
      i(1),
      t("}{"),
      i(2),
      t("}"),
      i(0),
    }, { name = "fraction", wordTrig = false }),
    auto("ee", { t("e^{ "), i(1), t(" }") }, { name = "exponential" }),
    auto("rm", { t("\\mathrm{"), i(1), t("}") }, { name = "roman math" }),
    auto("conj", "^{*}", { name = "conjugate" }),
    auto("bar", { t("\\bar{"), i(1), t("}") }, { name = "bar" }),
    auto("hat", { t("\\hat{"), i(1), t("}") }, { name = "hat" }),
    auto("dot", { t("\\dot{"), i(1), t("}") }, { name = "dot", priority = 1001 }),
    auto("2dot", { t("\\ddot{"), i(1), t("}") }, { name = "double dot" }),
    auto("vec", { t("\\vec{"), i(1), t("}") }, { name = "vector" }),
    auto("tilde", { t("\\tilde{"), i(1), t("}") }, { name = "tilde" }),
    auto("und", { t("\\underline{"), i(1), t("}") }, { name = "underline" }),
    auto("lim", {
      t("\\lim_{ "),
      i(1, "n"),
      t(" \\to "),
      i(2, "\\infty"),
      t(" } "),
      i(0),
    }, { name = "limit" }),
    auto("set", { t("\\{ "), i(1), t(" \\}"), i(0) }, { name = "set" }),
    auto("mcal", { t("\\mathcal{"), i(1), t("}") }, { name = "mathcal" }),
    auto("mbb", { t("\\mathbb{"), i(1), t("}") }, { name = "mathbb" }),
    auto("pa2", {
      t("\\frac{ \\partial^{2} "),
      i(1, "y"),
      t(" }{ \\partial "),
      i(2, "x"),
      t("^{2} } "),
      i(0),
    }, { name = "second partial derivative" }),
    auto("pa3", {
      t("\\frac{ \\partial^{3} "),
      i(1, "y"),
      t(" }{ \\partial "),
      i(2, "x"),
      t("^{3} } "),
      i(0),
    }, { name = "third partial derivative" }),
    auto("dint", {
      t("\\int_{"),
      i(1, "0"),
      t("}^{"),
      i(2, "\\infty"),
      t("} "),
      i(3),
      t(" \\, d"),
      i(4, "x"),
      i(0),
    }, { name = "definite integral" }),
    auto("oinf", {
      t("\\int_{0}^{\\infty} "),
      i(1),
      t(" \\, d"),
      i(2, "x"),
      i(0),
    }, { name = "integral zero to infinity" }),
    auto("infi", {
      t("\\int_{-\\infty}^{\\infty} "),
      i(1),
      t(" \\, d"),
      i(2, "x"),
      i(0),
    }, { name = "integral over real line" }),
    auto("int", { t("\\int "), i(1), t(" \\, d"), i(2, "x"), i(0) }, {
      name = "integral",
    }),
    auto("2int", "\\iint", { name = "double integral" }),
    auto("3int", "\\iiint", { name = "triple integral" }),
    auto("bra", { t("\\bra{"), i(1), t("} "), i(0) }, { name = "bra" }),
    auto("ket", { t("\\ket{"), i(1), t("} "), i(0) }, { name = "ket" }),
    auto("brk", {
      t("\\braket{ "),
      i(1),
      t(" | "),
      i(2),
      t(" } "),
      i(0),
    }, { name = "braket" }),
    auto("outp", {
      t("\\ket{"),
      i(1, "\\psi"),
      t("} \\bra{"),
      rep(1),
      t("}"),
      i(0),
    }, { name = "outer product" }),
    auto("pu", { t("\\pu{ "), i(1), t(" }") }, { name = "physical unit" }),
    auto("ce", { t("\\ce{ "), i(1), t(" }") }, { name = "chemical formula" }),
    auto("iso", {
      t("{}^{"),
      i(1, "4"),
      t("}_{"),
      i(2, "2"),
      t("}"),
      i(3, "He"),
    }, { name = "isotope" }),
    auto("avg", { t("\\langle "), i(1), t(" \\rangle "), i(0) }, {
      name = "angle brackets",
    }),
    auto("norm", { t("\\lVert "), i(1), t(" \\rVert "), i(0) }, { name = "norm" }),
    auto("mod", { t("|"), i(1), t("|"), i(0) }, { name = "absolute value" }),
    auto("lr(", { t("\\left( "), i(1), t(" \\right) "), i(0) }, {
      name = "scalable parentheses",
      wordTrig = false,
    }),
    auto("lr|", { t("\\left| "), i(1), t(" \\right| "), i(0) }, {
      name = "scalable bars",
      wordTrig = false,
    }),
    auto("lr{", { t("\\left\\{ "), i(1), t(" \\right\\} "), i(0) }, {
      name = "scalable braces",
      wordTrig = false,
    }),
    auto("lr[", { t("\\left[ "), i(1), t(" \\right] "), i(0) }, {
      name = "scalable brackets",
      wordTrig = false,
    }),
    auto("lra", { t("\\left\\langle "), i(1), t(" \\right\\rangle "), i(0) }, {
      name = "scalable angle brackets",
    }),
    auto("array", {
      t("\\begin{array}{"),
      i(1, "l"),
      t({ "}", "" }),
      i(2),
      t({ "", "\\end{array}" }),
    }, { name = "array environment" }),
    auto("larr", {
      t("\\left\\{\\begin{array}{"),
      i(1, "l"),
      t({ "}", "" }),
      i(2),
      t({ "", "\\end{array}\\right." }),
    }, { name = "left-braced array" }),
    auto("rarr", {
      t("\\left.\\begin{array}{"),
      i(1, "l"),
      t({ "}", "" }),
      i(2),
      t({ "", "\\end{array}\\right\\}" }),
    }, { name = "right-braced array" }),
    auto("tayl", {
      i(1, "f"),
      t("("),
      i(2, "x"),
      t(" + "),
      i(3, "h"),
      t(") = "),
      rep(1),
      t("("),
      rep(2),
      t(") + "),
      rep(1),
      t("'("),
      rep(2),
      t(")"),
      rep(3),
      t(" + "),
      rep(1),
      t("''("),
      rep(2),
      t(") \\frac{"),
      rep(3),
      t("^{2}}{2!} + \\dots"),
      i(0),
    }, { name = "Taylor expansion" }),
    regex_auto("([A-Za-z])bar", { t("\\bar{"), capture(1), t("}") }, "bar variable"),
    regex_auto("([A-Za-z])hat", { t("\\hat{"), capture(1), t("}") }, "hat variable"),
    regex_auto("([A-Za-z])ddot", { t("\\ddot{"), capture(1), t("}") }, "ddot variable", 1002),
    regex_auto("([A-Za-z])dot", { t("\\dot{"), capture(1), t("}") }, "dot variable", 1001),
    regex_auto("([A-Za-z])vec", { t("\\vec{"), capture(1), t("}") }, "vector variable"),
    regex_auto("([A-Za-z])tilde", { t("\\tilde{"), capture(1), t("}") }, "tilde variable"),
    regex_auto("([A-Za-z])und", { t("\\underline{"), capture(1), t("}") }, "underlined variable"),
    regex_auto("p2([A-Za-z])([A-Za-z])", {
      t("\\frac{ \\partial^{2} "),
      capture(1),
      t(" }{ \\partial "),
      capture(2),
      t("^{2} } "),
    }, "compact second partial derivative"),
    -- Prefer the literal shortcut when it also matches the compact derivative pattern.
    auto("para", "\\parallel", { name = "parallel", priority = 1001 }),
    regex_auto("pa([A-Za-z])([A-Za-z])", {
      t("\\frac{ \\partial "),
      capture(1),
      t(" }{ \\partial "),
      capture(2),
      t(" } "),
    }, "compact partial derivative"),
    regex_auto("d2([A-Za-z])([A-Za-z])", {
      t("\\frac{ d^{2}"),
      capture(1),
      t(" }{ d"),
      capture(2),
      t("^{2} } "),
    }, "compact second derivative"),
    regex_auto("de([A-Za-z])([A-Za-z])", {
      t("\\frac{ d"),
      capture(1),
      t(" }{ d"),
      capture(2),
      t(" } "),
    }, "compact derivative"),
    regex_auto("iden(%d)", {
      f(function(_, snip)
        local size = tonumber(snip.captures[1])
        local rows = {}
        for row = 1, size do
          local columns = {}
          for column = 1, size do
            columns[column] = row == column and "1" or "0"
          end
          rows[row] = table.concat(columns, " & ")
        end
        local output = "\\begin{pmatrix}\n"
          .. table.concat(rows, " \\\\\n")
          .. "\n\\end{pmatrix}"
        return vim.split(output, "\n", { plain = true })
      end),
    }, "identity matrix"),
  }

  local simple = {
    { "dsp", "\\displaystyle " },
    { "aa", "\\alpha" },
    { "bb", "\\beta" },
    { "cc", "\\chi" },
    { "gg", "\\gamma" },
    { "GG", "\\Gamma" },
    { "dd", "\\delta" },
    { "DD", "\\Delta" },
    { "@e", "\\epsilon" },
    { "@E", "\\epsilon" },
    { ":e", "\\varepsilon" },
    { ":E", "\\varepsilon" },
    { "@z", "\\zeta" },
    { "@Z", "\\zeta" },
    { "@t", "\\theta" },
    { "@T", "\\Theta" },
    { "@k", "\\kappa" },
    { "@K", "\\kappa" },
    { "@l", "\\lambda" },
    { "@L", "\\Lambda" },
    { "@m", "\\mu" },
    { "@M", "\\mu" },
    { "@r", "\\rho" },
    { "@R", "\\rho" },
    { "@s", "\\sigma" },
    { "@S", "\\Sigma" },
    { "ome", "\\omega" },
    { "@o", "\\omega" },
    { "@O", "\\Omega" },
    { "trace", "\\mathrm{Tr}" },
    { "det", "\\det" },
    { "re", "\\mathrm{Re}" },
    { "im", "\\mathrm{Im}" },
    { "ooo", "\\infty" },
    { "sum", "\\sum" },
    { "prod", "\\prod" },
    { "+-", "\\pm" },
    { "-+", "\\mp" },
    { "...", "\\dots" },
    { "<->", "\\leftrightarrow " },
    { "->", "\\to" },
    { "!>", "\\mapsto" },
    { "invs", "^{-1}" },
    { "||", "\\mid" },
    { "and", "\\cap" },
    { "orr", "\\cup" },
    { "inn", "\\in" },
    { "subeq", "\\subseteq" },
    { "=>", "\\implies" },
    { "=<", "\\impliedby" },
    { "iff", "\\iff" },
    { "exists", "\\exists" },
    { "===", "\\equiv" },
    { "Sq", "\\square" },
    { "!=", "\\neq" },
    { ">=", "\\geq" },
    { "<=", "\\leq" },
    { ">>", "\\gg" },
    { "<<", "\\ll" },
    { "~~", "\\sim" },
    { "approx", "\\approx" },
    { "prop", "\\propto" },
    { "nabl", "\\nabla" },
    { "del", "\\nabla" },
    { "xx", "\\times" },
    { "**", "\\cdot" },
    { "jj", "_{j}" },
    { "ii", "_{i}" },
    { "nn", "_{n}" },
    { "npp", "_{n+1}" },
    { "ipp", "_{i+1}" },
    { "jpp", "_{j+1}" },
    { "ell", "\\ell" },
    { "lll", "\\ell" },
    { "LL", "\\mathcal{L}" },
    { "HH", "\\mathcal{H}" },
    { "CC", "\\mathbb{C}" },
    { "RR", "\\mathbb{R}" },
    { "ZZ", "\\mathbb{Z}" },
    { "NN", "\\mathbb{N}" },
    { "II", "\\mathbb{1}" },
    { "AA", "\\mathcal{A}" },
    { "BB", "\\mathbf{B}" },
    { "EE", "\\mathbf{E}" },
    { ":i", "\\mathbf{i}" },
    { ":j", "\\mathbf{j}" },
    { ":k", "\\mathbf{k}" },
    { ":x", "\\hat{\\mathbf{x}}" },
    { ":y", "\\hat{\\mathbf{y}}" },
    { ":z", "\\hat{\\mathbf{z}}" },
    { "dtfrac", "\\frac{d}{dt} " },
    { "oint", "\\oint" },
    { "hsin", "\\sinh " },
    { "hcos", "\\cosh " },
    { "htan", "\\tanh " },
    { "kbt", "k_{B}T" },
    { "hba", "\\hbar" },
    { "dag", "^{\\dagger}" },
    { "o+", "\\oplus " },
    { "ox", "\\otimes " },
    { "msun", "M_{\\odot}" },
    { "solm", "M_{\\odot}" },
    { "hel4", "{}^{4}_{2}He " },
    { "hel3", "{}^{3}_{2}He " },
  }

  for _, definition in ipairs(simple) do
    autosnippets[#autosnippets + 1] = auto(definition[1], definition[2], {
      name = definition[2],
      wordTrig = definition[1]:match("^[%a]+$") ~= nil,
    })
  end

  local environments = {
    pmat = "pmatrix",
    bmat = "bmatrix",
    Bmat = "Bmatrix",
    vmat = "vmatrix",
    Vmat = "Vmatrix",
    case = "cases",
    align = "align",
    matrix = "matrix",
  }
  for trigger, environment_name in pairs(environments) do
    autosnippets[#autosnippets + 1] = environment(trigger, environment_name)
  end

  for _, trig_function in ipairs({
    "sin",
    "cos",
    "tan",
    "cot",
    "csc",
    "sec",
    "arcsin",
    "arccos",
    "arctan",
  }) do
    autosnippets[#autosnippets + 1] = auto(trig_function, "\\" .. trig_function .. " ", {
      name = "\\" .. trig_function,
    })
  end

  return snippets, autosnippets
end

return build
