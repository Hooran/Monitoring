<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="IntranetRequestHandler.ContentPages.ICT.Monitoring.Default" %>
<%@ Register Assembly="Telerik.Web.UI" Namespace="Telerik.Web.UI" TagPrefix="telerik" %>
<%@ Register Assembly="Telerik.Web.UI" Namespace="Telerik.Web.UI.Skins" TagPrefix="telerik" %>

<html>
<head id="Head" runat="server">
    <script src="Scripts/jquery-1.6.4.js"></script>
    <link href="Styles/Style.css" rel="stylesheet" />
    <script type="text/javascript">
        $(document).ready(function () {
            var monthNames = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
            var dayNames = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]

            setInterval(function () {
                var currentDateTime = new Date();

                currentDateTime.setDate(currentDateTime.getDate());
                $('#date').html(dayNames[currentDateTime.getDay()] + " " + currentDateTime.getDate() + " " + monthNames[currentDateTime.getMonth()] + " " + currentDateTime.getFullYear());

                var hours = new Date().getHours();
                var minutes = new Date().getMinutes();

                $("#hours").html(hours > 12 ? hours - 12 : hours);
                $("#minutes").html((minutes < 10 ? "0" : "") + minutes);
                $("#meridiem").html(hours > 11 ? "PM" : "AM");
            }, 1000);
        });
    </script>
    <style type="text/css">
        .total {
            width: 16.5%;
        }
    </style>

    <title>IT Tickets Widgets</title>
</head>
<body class="body">
    <form id="fromDefault" runat="server">
        <div>
            <asp:ScriptManager ID="scriptManager" runat="server"></asp:ScriptManager>
            <asp:Timer ID="timer" Interval="8000" runat="server" OnTick="timer_Tick"></asp:Timer>
            <div class="topSection">
                <table border="0" class="contentTop" style="width: 100%">
                    <tr>
                        <td style="text-align: left; vertical-align: central; width: 38%">
                            <div id="date"></div>
                        </td>
                        <td style="text-align: center; height: 50px">
                            <asp:UpdatePanel ID="updatePanelName" runat="server">
                                <ContentTemplate>
                                    <asp:Label ID="lblPanelName" runat="server" CssClass="itemMedium"></asp:Label>
                                </ContentTemplate>
                            </asp:UpdatePanel>
                        </td>
                        <td style="text-align: right; vertical-align: central; width: 38%">
                            <span id="hours"></span><span id="point">:</span><span id="minutes"></span> <span id="meridiem"></span>
                        </td>
                    </tr>
                </table>
            </div>
            <asp:UpdatePanel ID="updatePanelInformation" runat="server">
                <ContentTemplate>
                    <asp:Panel ID="panelOne" runat="server">
                        <table border="0" class="withFullLength itemLarge">
                            <tr>
                                <td class="total">
                                    <asp:Label ID="lblTicketsTotalLabel" runat="server" Text="Total"></asp:Label><br />
                                </td>
                                <td class="total">
                                    <asp:Label ID="lblTicketsTotal" runat="server" ForeColor="#ffff00" Text=""></asp:Label>
                                </td>
                                <td class="total">
                                    <asp:Label ID="lblTicketsNewTotallabel" runat="server" Text="New"></asp:Label><br />
                                </td>
                                <td class="total">
                                    <asp:Label ID="lblTicketsNewTotal" runat="server" ForeColor="#ffff00" Text=""></asp:Label>
                                </td>
                                <td class="total">
                                    <asp:Label ID="lblTicketsStalledTotalLabel" runat="server" Text="Stalled"></asp:Label><br />
                                </td>
                                <td class="total">
                                    <asp:Label ID="lblTicketsStalledTotal" runat="server" ForeColor="#ffff00" Text=""></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <telerik:RadLinearGauge ID="radRadialGaugeTotal" runat="server" Scale-Vertical="false" Pointer-Color="Yellow">
                                        <Pointer Shape="BarIndicator" Value="15">
                                            <Track Opacity="0.2" />
                                        </Pointer>
                                        <Scale MinorTicks-Visible="false" Max="200">
                                            <Labels Format="{0}" Visible="false" />
                                            <MajorTicks Visible="false" Size="40" />
                                        </Scale>
                                    </telerik:RadLinearGauge>
                                </td>
                                <td colspan="2">
                                    <telerik:RadLinearGauge ID="radRadialGaugeNew" runat="server" Scale-Vertical="false" Pointer-Color="Yellow">
                                        <Pointer Shape="BarIndicator" Value="15">
                                            <Track Opacity="0.2" />
                                        </Pointer>
                                        <Scale MinorTicks-Visible="false" Max="200">
                                            <Labels Format="{0}" Visible="false" />
                                            <MajorTicks Visible="false" Size="40" />
                                        </Scale>
                                    </telerik:RadLinearGauge>
                                </td>
                                <td colspan="2">
                                    <telerik:RadLinearGauge ID="radRadialGaugeStalled" runat="server" Scale-Vertical="false" Pointer-Color="Yellow">
                                        <Pointer Shape="BarIndicator" Value="15">
                                            <Track Opacity="0.2" />
                                        </Pointer>
                                        <Scale MinorTicks-Visible="false">
                                            <Labels Format="{0}" Visible="false" />
                                            <MajorTicks Visible="false" Size="40" />
                                        </Scale>
                                    </telerik:RadLinearGauge>
                                </td>
                            </tr>
                        </table>
                        <table border="0" class="withFullLength itemLarge">
                            <tr>
                                <td style="vertical-align: top">
                                    <telerik:RadGrid ID="radGridStaffTickets" runat="server" AllowPaging="False" PagerStyle-Position="Top"
                                        AutoGenerateColumns="False" MasterTableView-AllowFilteringByColumn="false"
                                        Skin="Black" HeaderStyle-Height="58" HeaderStyle-CssClass="itemMedium">
                                        <PagerStyle Position="Top" />
                                        <MasterTableView Width="100%" DataKeyNames="Technician" AllowMultiColumnSorting="True">
                                            <Columns>
                                                <telerik:GridBoundColumn SortExpression="Technician" HeaderText="Name" HeaderButtonType="TextButton"
                                                    DataField="Technician" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="Contains" ShowFilterIcon="true">
                                                    <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Height="55" CssClass="itemMedium" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn SortExpression="CurrentNumberOfTickets" HeaderText="Tickets" HeaderButtonType="TextButton"
                                                    DataField="CurrentNumberOfTickets" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="Contains" ShowFilterIcon="true">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" CssClass="itemMedium" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                            <NoRecordsTemplate>
                                                <div class="noData">There are no tickets.</div>
                                            </NoRecordsTemplate>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </asp:Panel>
                    <asp:Panel ID="panelTwo" runat="server">
                        <table border="0" class="withFullLength itemMedium">
                            <tr>
                                <td style="text-align: center; vertical-align: top">
                                    <telerik:RadGrid ID="radGridNewTickets" runat="server" AllowPaging="False" PagerStyle-Position="Top"
                                        AutoGenerateColumns="False" MasterTableView-AllowFilteringByColumn="false"
                                        Skin="Black" HeaderStyle-Wrap="true" ItemStyle-Wrap="true">
                                        <PagerStyle Position="Top" />
                                        <MasterTableView Width="100%" DataKeyNames="Requestor" AllowMultiColumnSorting="True">
                                            <Columns>
                                                <telerik:GridBoundColumn HeaderText="Requestor" HeaderButtonType="TextButton" DataField="Requestor" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="Contains" ShowFilterIcon="true">
                                                    <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" Width="25%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Updated" HeaderButtonType="TextButton" DataField="LastUpdatedDate" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="Contains" ShowFilterIcon="true">
                                                    <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" Width="20%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Technician" HeaderButtonType="TextButton" DataField="Technician" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="Contains" ShowFilterIcon="true">
                                                    <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" Width="20%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="New Ticket" HeaderButtonType="TextButton" DataField="Name" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="Contains" ShowFilterIcon="true">
                                                    <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium yellow" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                            <NoRecordsTemplate>
                                                <div class="noData">There are no new tickets.</div>
                                            </NoRecordsTemplate>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="radGridOldTickets" runat="server" AllowPaging="False" PagerStyle-Position="Top"
                                        AutoGenerateColumns="False" MasterTableView-AllowFilteringByColumn="false"
                                        Skin="Black" HeaderStyle-Wrap="true" ItemStyle-Wrap="true">
                                        <PagerStyle Position="Top" />
                                        <MasterTableView Width="100%" DataKeyNames="Requestor" AllowMultiColumnSorting="True" ShowHeader="false">
                                            <Columns>
                                                <telerik:GridBoundColumn HeaderText="Requestor" HeaderButtonType="TextButton" DataField="Requestor" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="Contains" ShowFilterIcon="true">
                                                    <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" Width="25%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Updated" HeaderButtonType="TextButton" DataField="LastUpdatedDate" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="Contains" ShowFilterIcon="true">
                                                    <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" Width="20%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Technician" HeaderButtonType="TextButton" DataField="Technician" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="Contains" ShowFilterIcon="true">
                                                    <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" Width="20%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Old Ticket" HeaderButtonType="TextButton" DataField="Name" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="Contains" ShowFilterIcon="true">
                                                    <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium oldTicket" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                            <NoRecordsTemplate>
                                                <div class="noData">There are no old tickets.</div>
                                            </NoRecordsTemplate>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </asp:Panel>
                    <asp:Panel ID="panelThree" runat="server">
                        <telerik:RadGrid ID="radGridRepairs" runat="server" AllowPaging="False" PagerStyle-Position="Top"
                            AutoGenerateColumns="False" MasterTableView-AllowFilteringByColumn="false"
                            Skin="Black" HeaderStyle-Wrap="true" ItemStyle-Wrap="true">
                            <PagerStyle Position="Top" />
                            <MasterTableView Width="100%" DataKeyNames="Model" AllowMultiColumnSorting="True">
                                <Columns>
                                    <telerik:GridBoundColumn HeaderText="Model" HeaderButtonType="TextButton" DataField="Model">
                                        <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" Width="30%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium yellow" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Name" HeaderButtonType="TextButton" DataField="Name">
                                        <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Location" HeaderButtonType="TextButton" DataField="Location">
                                        <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Equipment" HeaderButtonType="TextButton" DataField="EquipmentType">
                                        <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Logged Date" HeaderButtonType="TextButton" DataField="LoggedDate">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" CssClass="itemMedium" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                                <NoRecordsTemplate>
                                    <div class="noData">There are no repairs.</div>
                                </NoRecordsTemplate>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </asp:Panel>
                    <asp:Panel ID="panelFour" runat="server">
                        <telerik:RadGrid ID="radGridLoans" runat="server" AllowPaging="False" PagerStyle-Position="Top"
                            AutoGenerateColumns="False" MasterTableView-AllowFilteringByColumn="false"
                            Skin="Black" HeaderStyle-Wrap="true" ItemStyle-Wrap="true">
                            <PagerStyle Position="Top" />
                            <MasterTableView Width="100%" DataKeyNames="Name" AllowMultiColumnSorting="True">
                                <Columns>
                                    <telerik:GridBoundColumn HeaderText="Name" HeaderButtonType="TextButton" DataField="Name">
                                        <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium yellow" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Equipment" HeaderButtonType="TextButton" DataField="EquipmentType">
                                        <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Model" HeaderButtonType="TextButton" DataField="Model">
                                        <HeaderStyle HorizontalAlign="Left" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" CssClass="itemMedium" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Due Date" HeaderButtonType="TextButton" DataField="DueDate">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" CssClass="itemMedium" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Overdue" HeaderButtonType="TextButton" DataField="Overdue">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Font-Bold="true" CssClass="itemMedium" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" CssClass="itemMedium" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                                <NoRecordsTemplate>
                                    <div class="noData">There are no overdue loans.</div>
                                </NoRecordsTemplate>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </asp:Panel>
                    <asp:Panel ID="panelFive" runat="server">
                        <table border="0" class="withFullLength">
                            <tr>
                                <td style="width:10%"></td>
                                <td>
                                    <telerik:RadHtmlChart runat="server" ID="radHtmlChartRepair" Height="240px" PlotArea-YAxis-LabelsAppearance-Visible="false" Width="100%">
                                        <ChartTitle Text="Repairs">
                                            <Appearance>
                                                <TextStyle Color="White" FontSize="35" FontFamily="Verdana" Bold="true" />
                                            </Appearance>
                                        </ChartTitle>
                                        <PlotArea>
                                            <Series>
                                                <telerik:BarSeries Name="Field" DataFieldY="Count">
                                                    <LabelsAppearance Visible="true" Color="White">
                                                        <TextStyle FontSize="30" Bold="true" Margin="10" />
                                                    </LabelsAppearance>
                                                    <Appearance>
                                                        <FillStyle BackgroundColor="Yellow" />
                                                    </Appearance>
                                                </telerik:BarSeries>
                                            </Series>
                                            <XAxis DataLabelsField="Field" Color="White">
                                                <MinorGridLines Visible="false"></MinorGridLines>
                                                <MajorGridLines Visible="false"></MajorGridLines>
                                                <LabelsAppearance>
                                                    <TextStyle FontSize="30" Bold="true" />
                                                </LabelsAppearance>
                                            </XAxis>
                                            <YAxis>
                                                <MinorGridLines Visible="false"></MinorGridLines>
                                                <LabelsAppearance>
                                                    <TextStyle FontSize="30" />
                                                </LabelsAppearance>
                                            </YAxis>
                                        </PlotArea>
                                        <Legend>
                                            <Appearance Visible="false" Position="Bottom"></Appearance>
                                        </Legend>
                                    </telerik:RadHtmlChart>
                                    <asp:Panel ID="pnlChartRepairNoData" runat="server">
                                        <div class="noData">There are no repairs.</div>
                                    </asp:Panel>
                                </td>
                                <td style="width:10%"></td>
                            </tr>
                            <tr>
                                <td colspan="3">
                                    <br />
                                    <br />
                                </td>
                            </tr>
                            <tr>
                                <td style="width:10%"></td>
                                <td>
                                    <telerik:RadHtmlChart runat="server" ID="radHtmlChartLoans" Height="240px" PlotArea-YAxis-LabelsAppearance-Visible="false" Width="100%">
                                        <ChartTitle Text="Loans">
                                            <Appearance>
                                                <TextStyle Color="White" FontSize="35" FontFamily="Verdana" Bold="true" />
                                            </Appearance>
                                        </ChartTitle>
                                        <PlotArea>
                                            <Series>
                                                <telerik:BarSeries Name="Field" DataFieldY="Count">
                                                    <LabelsAppearance Visible="true" Color="White">
                                                        <TextStyle FontSize="30" Bold="true" />
                                                    </LabelsAppearance>
                                                    <Appearance>
                                                        <FillStyle BackgroundColor="#CFCFCF" />
                                                    </Appearance>
                                                </telerik:BarSeries>
                                            </Series>
                                            <XAxis DataLabelsField="Field" Color="White">
                                                <MinorGridLines Visible="false"></MinorGridLines>
                                                <MajorGridLines Visible="false"></MajorGridLines>
                                                <LabelsAppearance>
                                                    <TextStyle FontSize="30" Bold="true" />
                                                </LabelsAppearance>
                                            </XAxis>
                                            <YAxis>
                                                <MinorGridLines Visible="false"></MinorGridLines>
                                                <LabelsAppearance>
                                                    <TextStyle FontSize="30" />
                                                </LabelsAppearance>
                                            </YAxis>
                                        </PlotArea>
                                        <Legend>
                                            <Appearance Visible="false" Position="Bottom"></Appearance>
                                        </Legend>
                                    </telerik:RadHtmlChart>
                                    <asp:Panel ID="pnlChartLoansNoData" runat="server">
                                        <div class="noData">There are no loans.</div>
                                    </asp:Panel>
                                </td>
                                <td style="width:10%"></td>
                            </tr>
                        </table>
                    </asp:Panel>
                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="timer" />
                </Triggers>
            </asp:UpdatePanel>
        </div>
    </form>
</body>
</html>
