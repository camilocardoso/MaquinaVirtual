import webbrowser

url = "https://www.nfe.fazenda.gov.br/portal/consultaRecaptcha.aspx?tipoConsulta=resumo&tipoConteudo=7PhJ+gAVw2g="
xml = '51000140550010000008901923240415579260005004'
webbrowser.open(url)
wait(4)
if exists("1765909785608.png"):
    click(Pattern("1765909805377.png").targetOffset(-150,-59))
    wait(1)
    type(xml)
    wait(1)
    click(Pattern("1765909877162.png").targetOffset(-131,-14))
    wait(2)
    click(Pattern("1765909913974.png").targetOffset(-29,-7))
    
