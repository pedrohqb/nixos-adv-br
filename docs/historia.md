# História do projeto

O nixos-adv-br nasceu em novembro de 2026, quando o autor, advogado e usuário de Linux, decidiu levar para o NixOS a estação de trabalho que já usava no dia a dia do escritório. A ideia era que qualquer advogado pudesse ter o mesmo resultado instalando o NixOS pelo instalador gráfico e rodando um único comando.

## De onde veio a lista de programas

A lista partiu de duas outras que o autor mantinha:

- a dos programas que instalava sobre o Bluefin, uma variante do Fedora com GNOME ([`gnome.Brewfile`](https://github.com/pedrohqb/brewfile), também com uma lista de jogos), que deu as categorias dos extras;
- a dos pacotes da sua instalação do CachyOS, uma distribuição derivada do Arch ([`package-list`](https://github.com/pedrohqb/package-list)), de onde vieram as ferramentas de terminal, os drivers de impressora, algumas configurações, como o plugin de VPN e a impressora virtual em PDF.

Das ferramentas de terminal, ficaram só as de uso diário. As de diagnóstico de hardware, que lá serviam ao próprio instalador, saíram: no NixOS, `nix shell nixpkgs#<nome>` as traz quando for preciso.

## De onde veio o comportamento

O jeito de funcionar segue o do Bluefin: atualizações automáticas que só entram no boot seguinte, o firewalld, o terminal Ptyxis, as extensões do GNOME já ligadas (Dash to Dock, Blur my Shell, AppIndicator) e os botões de minimizar e maximizar nas janelas. O NixOS acrescenta o que nenhuma das duas distribuições tem: o sistema inteiro descrito em arquivos, e cada versão anterior disponível no menu de boot.

## Escolhas que merecem explicação

- **Programas nativos primeiro.** O que existe no nixpkgs vem de lá; Flatpak só para o que não existe: o Tessera e suas extensões, o PJeOffice Pro, o PJe-Calc, o Flatseal e os aplicativos de IA.
- **Assinadores web.** No começo, os programas da Lacuna, da Softplan e da Certisign eram baixados pelo próprio Nix, com o sha256 fixado. Mas os fornecedores só mantêm no ar a versão mais recente, no mesmo endereço: cada versão nova quebraria a instalação de todo mundo. Os programas passaram a vir das extensões do Tessera no FlatPark, que acompanham os fornecedores toda semana, e o Nix monta só o ambiente que os roda com os navegadores nativos.
- **Antigravity.** O pacote `antigravity` do nixpkgs é o Antigravity IDE, um editor no estilo do VS Code. A central de agentes do Google, o Antigravity 2.0, só existe no FlatPark.
- **yt-dlp com Node.js.** No nixpkgs, o yt-dlp usa o Deno para os vídeos do YouTube. Em novembro de 2026, o Deno do NixOS 26.05 deixou de compilar e não estava no cache, o que derrubava a instalação; o yt-dlp passou a usar o Node.js.
- **Ramo estável.** Os computadores seguem o ramo `estavel`, que só avança quando a avaliação automática do `main` passa.
- **Papéis de parede.** A coleção [dwt1/wallpapers](https://gitlab.com/dwt1/wallpapers) entra empacotada no Nix, numa revisão fixa: tudo instalado de uma vez, sem programa baixando nada depois. O padrão é escolhido a partir da revisão, então muda quando a coleção é atualizada no projeto.
