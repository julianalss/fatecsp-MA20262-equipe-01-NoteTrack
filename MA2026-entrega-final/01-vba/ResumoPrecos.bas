Attribute VB_Name = "ResumoPrecos"
'==============================================================================
' NoteTrack - Etapa 4 (VBA)
' Macro GerarResumoPrecos: gera a aba Resumo_dd-mm-aaaa com o preço médio
' por modelo, o mais caro e o mais barato, o preço médio por processador e
' por tipo de GPU, e marca em vermelho os modelos acima da média geral.
' Opcional: exporta o resumo em PDF na pasta relatorios\.
' Lê fAnuncios e dModelo direto do Modelo de Dados da Etapa 3 (consulta DAX via ADO):
' a macro consome o modelo, não redigita nem copia dados.
' Arquivo: NoteTrack_04_VBA.xlsm (cópia da Etapa 3 salva como .xlsm).
'==============================================================================
Option Explicit

Public Sub GerarResumoPrecos()
    Dim wb As Workbook, ws As Worksheet
    Dim nomeAba As String, i As Long, n As Long, lin As Long
    Dim dadosF As Variant, dadosM As Variant
    Dim modelos As Object, cpus As Object, gpus As Object, nomes As Object, marcas As Object
    Dim chave As Variant, totalGeral As Double, mediaGeral As Double, preco As Double
    Dim listaMod() As Variant

    Set wb = ThisWorkbook

    ' 1) atualizar os dados antes do resumo (opcional)
    If MsgBox("Atualizar as consultas (Atualizar Tudo) antes de gerar o resumo?", vbYesNo + vbQuestion, "NoteTrack") = vbYes Then
        wb.RefreshAll
        Application.CalculateUntilAsyncQueriesDone
    End If

    ' 2) ler as tabelas do Modelo de Dados para a memória (GetRows: campo x linha, base 0)
    On Error GoTo FalhaModelo
    dadosF = LerDax(wb, "EVALUATE SELECTCOLUMNS ( fAnuncios, ""Cod"", fAnuncios[Cod_Modelo], ""Preco"", fAnuncios[Preco_BRL], " & _
                        """CPU"", fAnuncios[CPU_Padrao], ""GPU"", fAnuncios[GPU_Tipo] )")
    dadosM = LerDax(wb, "EVALUATE SELECTCOLUMNS ( dModelo, ""Cod"", dModelo[Cod_Modelo], ""Modelo"", dModelo[Modelo], ""Marca"", dModelo[Marca] )")
    On Error GoTo 0
    Set nomes = CreateObject("Scripting.Dictionary")
    Set marcas = CreateObject("Scripting.Dictionary")
    For i = 0 To UBound(dadosM, 2)
        nomes(CStr(dadosM(0, i))) = dadosM(1, i)
        marcas(CStr(dadosM(0, i))) = dadosM(2, i)
    Next i

    ' 3) acumular quantidade, soma, mínimo e máximo
    Set modelos = CreateObject("Scripting.Dictionary")
    Set cpus = CreateObject("Scripting.Dictionary")
    Set gpus = CreateObject("Scripting.Dictionary")
    n = UBound(dadosF, 2) + 1
    For i = 0 To n - 1
        preco = CDbl(dadosF(1, i))
        totalGeral = totalGeral + preco
        Acumular modelos, CStr(dadosF(0, i)), preco
        Acumular cpus, CStr(dadosF(2, i)), preco
        Acumular gpus, CStr(dadosF(3, i)), preco
    Next i
    mediaGeral = totalGeral / n

    ' 4) criar (ou recriar) a aba do dia
    nomeAba = "Resumo_" & Format(Date, "dd-mm-yyyy")
    Application.DisplayAlerts = False
    On Error Resume Next: wb.Worksheets(nomeAba).Delete: On Error GoTo 0
    Application.DisplayAlerts = True
    Set ws = wb.Worksheets.Add(After:=wb.Worksheets(wb.Worksheets.Count))
    ws.Name = nomeAba

    ws.Range("A1").Value = "NoteTrack - Resumo de preços dos notebooks lançados em 2025"
    ws.Range("A1").Font.Bold = True: ws.Range("A1").Font.Size = 14
    ws.Range("A2").Value = "Gerado em " & Format(Now, "dd/mm/yyyy hh:mm")
    ws.Range("A4").Value = "Anúncios analisados": ws.Range("B4").Value = n
    ws.Range("A5").Value = "Modelos analisados": ws.Range("B5").Value = modelos.Count
    ws.Range("A6").Value = "Preço médio geral": ws.Range("B6").Value = mediaGeral
    ws.Range("B6").NumberFormat = """R$"" #,##0.00"
    ws.Range("A4:A6").Font.Bold = True

    ' 5) preço médio por modelo (ordenado do mais caro para o mais barato)
    lin = 8
    Cabecalho ws, lin, Array("Modelo", "Marca", "Anúncios", "Preço médio", "Preço mínimo", "Preço máximo", "Variação vs média geral")
    listaMod = OrdenarPorMedia(modelos)
    For i = LBound(listaMod) To UBound(listaMod)
        chave = listaMod(i)
        lin = lin + 1
        ws.Cells(lin, 1).Value = nomes(chave)
        ws.Cells(lin, 2).Value = marcas(chave)
        ws.Cells(lin, 3).Value = modelos(chave)(0)
        ws.Cells(lin, 4).Value = modelos(chave)(1) / modelos(chave)(0)
        ws.Cells(lin, 5).Value = modelos(chave)(2)
        ws.Cells(lin, 6).Value = modelos(chave)(3)
        ws.Cells(lin, 7).Value = ws.Cells(lin, 4).Value / mediaGeral - 1
        ' alerta: modelo acima da média geral em vermelho, abaixo em verde
        If ws.Cells(lin, 7).Value > 0 Then
            ws.Range(ws.Cells(lin, 1), ws.Cells(lin, 7)).Interior.Color = RGB(255, 199, 206)
        Else
            ws.Range(ws.Cells(lin, 1), ws.Cells(lin, 7)).Interior.Color = RGB(198, 239, 206)
        End If
    Next i
    ws.Range(ws.Cells(9, 4), ws.Cells(lin, 6)).NumberFormat = """R$"" #,##0.00"
    ws.Range(ws.Cells(9, 7), ws.Cells(lin, 7)).NumberFormat = "+0.0%;-0.0%"

    lin = lin + 2
    ws.Cells(lin, 1).Value = "Mais caro: " & nomes(listaMod(LBound(listaMod))) & " (" & Format(modelos(listaMod(LBound(listaMod)))(1) / modelos(listaMod(LBound(listaMod)))(0), "R$ #,##0.00") & ")"
    ws.Cells(lin + 1, 1).Value = "Mais barato: " & nomes(listaMod(UBound(listaMod))) & " (" & Format(modelos(listaMod(UBound(listaMod)))(1) / modelos(listaMod(UBound(listaMod)))(0), "R$ #,##0.00") & ")"
    ws.Range(ws.Cells(lin, 1), ws.Cells(lin + 1, 1)).Font.Bold = True

    ' 6) preço médio por processador e por tipo de GPU
    lin = lin + 3
    lin = TabelaSimples(ws, lin, "Processador", cpus)
    lin = lin + 2
    lin = TabelaSimples(ws, lin, "Tipo de GPU", gpus)

    ws.Columns("A:G").AutoFit
    ws.Activate

    ' 7) opcional: PDF em relatorios\
    If MsgBox("Exportar este resumo em PDF na pasta relatorios?", vbYesNo + vbQuestion, "NoteTrack") = vbYes Then
        Dim pastaPdf As String
        pastaPdf = wb.Path & "\relatorios\"
        If Dir(pastaPdf, vbDirectory) = "" Then MkDir pastaPdf
        ws.ExportAsFixedFormat Type:=xlTypePDF, Filename:=pastaPdf & nomeAba & ".pdf", OpenAfterPublish:=False
        MsgBox "PDF salvo em " & pastaPdf & nomeAba & ".pdf", vbInformation
    End If
    Exit Sub
FalhaModelo:
    MsgBox "Não consegui ler o Modelo de Dados (" & Err.Description & ")." & vbCrLf & _
           "Abra Dados > Atualizar Tudo e tente de novo.", vbCritical
End Sub

' roda uma consulta DAX no Modelo de Dados desta pasta e devolve as linhas (campo x linha)
Private Function LerDax(wb As Workbook, dax As String) As Variant
    Dim rs As Object
    wb.Model.Initialize
    Set rs = CreateObject("ADODB.Recordset")
    rs.Open dax, wb.Model.DataModelConnection.ModelConnection.ADOConnection
    LerDax = rs.GetRows
    rs.Close
End Function

' cria a aba Painel com um botão que roda a macro
Public Sub CriarBotaoPainel()
    Dim ws As Worksheet, btn As Object
    On Error Resume Next
    Set ws = ThisWorkbook.Worksheets("Painel")
    On Error GoTo 0
    If ws Is Nothing Then
        Set ws = ThisWorkbook.Worksheets.Add(Before:=ThisWorkbook.Worksheets(1))
        ws.Name = "Painel"
    End If
    ws.Buttons.Delete
    ws.Range("B2").Value = "NoteTrack - Painel"
    ws.Range("B2").Font.Bold = True: ws.Range("B2").Font.Size = 16
    Set btn = ws.Buttons.Add(ws.Range("B4").Left, ws.Range("B4").Top, 220, 36)
    btn.Caption = "Gerar resumo de preços"
    btn.OnAction = "GerarResumoPrecos"
End Sub

' guarda em cada chave: (0) quantidade, (1) soma, (2) mínimo, (3) máximo
Private Sub Acumular(d As Object, chave As String, valor As Double)
    Dim v As Variant
    If d.Exists(chave) Then
        v = d(chave)
        v(0) = v(0) + 1
        v(1) = v(1) + valor
        If valor < v(2) Then v(2) = valor
        If valor > v(3) Then v(3) = valor
        d(chave) = v
    Else
        d(chave) = Array(1, valor, valor, valor)
    End If
End Sub

Private Function OrdenarPorMedia(d As Object) As Variant
    Dim k As Variant, i As Long, j As Long, tmp As Variant
    k = d.Keys
    For i = LBound(k) To UBound(k) - 1
        For j = i + 1 To UBound(k)
            If d(k(j))(1) / d(k(j))(0) > d(k(i))(1) / d(k(i))(0) Then
                tmp = k(i): k(i) = k(j): k(j) = tmp
            End If
        Next j
    Next i
    OrdenarPorMedia = k
End Function

Private Function TabelaSimples(ws As Worksheet, lin As Long, titulo As String, d As Object) As Long
    Dim k As Variant, i As Long, ini As Long
    Cabecalho ws, lin, Array(titulo, "Anúncios", "Preço médio")
    ini = lin + 1
    k = OrdenarPorMedia(d)
    For i = LBound(k) To UBound(k)
        lin = lin + 1
        ws.Cells(lin, 1).Value = k(i)
        ws.Cells(lin, 2).Value = d(k(i))(0)
        ws.Cells(lin, 3).Value = d(k(i))(1) / d(k(i))(0)
    Next i
    ws.Range(ws.Cells(ini, 3), ws.Cells(lin, 3)).NumberFormat = """R$"" #,##0.00"
    TabelaSimples = lin
End Function

Private Sub Cabecalho(ws As Worksheet, lin As Long, titulos As Variant)
    Dim i As Long
    For i = LBound(titulos) To UBound(titulos)
        With ws.Cells(lin, i - LBound(titulos) + 1)
            .Value = titulos(i)
            .Font.Bold = True
            .Font.Color = RGB(255, 255, 255)
            .Interior.Color = RGB(31, 78, 120)
        End With
    Next i
End Sub
