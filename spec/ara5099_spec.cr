require "./spec_helper"

describe Ara5099 do
  it "catalogues 99 agents and calculates the deterministic demo" do
    Ara5099::AGENTS.should eq(99)
    r = Ara5099.demo
    r[0].should be_close(0.0, 0.01)
    r[1].should be_close(0.0, 0.01)
    r[2].should be_close(99.0, 0.01)
    r[3].should be_close(100.0, 0.01)
  end

  it "matches a hand-checked case" do
    r = Ara5099.calculate(20.0, 5.0, 2.0, 5.0, 1)
    r[0].should be_close(15.0, 0.01)
    r[1].should be_close(3.0, 0.01)
    r[2].should be_close(15.0, 0.01)
    r[3].should be_close(25.0, 0.01)
  end

  it "embeds the whole family with search and theme/role filters" do
    page = Ara5099::PAGE
    page.should contain(%("n": 5000))
    page.should contain(%("n": 5049))
    page.should contain(%("n": 5050))
    page.should contain(%("n": 5098))
    page.should contain(%(id="q"))
    page.should contain(%(id="theme"))
    page.should contain(%(id="role"))
  end

  it "is educational: protected works in short credited excerpts only" do
    page = Ara5099::PAGE
    page.should contain("protected works only in short credited excerpts")
    page.should contain("obras protegidas só em trechos curtos com crédito")
    page.should contain("obras protegidas solo en fragmentos cortos con crédito")
    File.read("README.md").should contain("protected works only in short credited excerpts")
    File.read("README.pt-BR.md").should contain("obras protegidas só em trechos curtos com crédito")
    File.read("README.es.md").should contain("obras protegidas solo en fragmentos cortos con crédito")
  end

  it "rejects negative inputs and bad variants" do
    expect_raises(ArgumentError) { Ara5099.calculate(-1.0, 1.0, 1.0, 1.0) }
    expect_raises(ArgumentError) { Ara5099.calculate(1.0, 1.0, 1.0, 1.0, 9) }
  end

  it "serves a trilingual page (EN default, PT, ES) with a saved preference" do
    page = Ara5099::PAGE
    page.should contain(%("en"))
    page.should contain(%("pt"))
    page.should contain(%("es"))
    page.should contain("localStorage")
    page.should contain(%(data-lang="pt"))
    page.should contain(%(data-lang="es"))
  end

  it "ships three linked READMEs" do
    File.read("README.md").should contain("README.pt-BR.md")
    File.read("README.md").should contain("README.es.md")
    File.exists?("README.pt-BR.md").should be_true
    File.exists?("README.es.md").should be_true
  end

  it "is an accessibility example: skip link, visible focus, aria-live, reduced motion, alt text" do
    page = Ara5099::PAGE
    page.should contain(%(class="skip"))
    page.should contain(":focus-visible")
    page.should contain(%(aria-live="polite"))
    page.should contain("prefers-reduced-motion")
    page.should contain(%(role="img"))
    File.read("README.md").should contain("![demo](assets/demo.gif)")
    File.read("README.md").should contain(%(alt="))
  end

  it "renders a deterministic chart" do
    Ara5099.grafico_svg.should eq(Ara5099.grafico_svg)
    Ara5099.grafico_svg.should contain("<svg")
  end
end
