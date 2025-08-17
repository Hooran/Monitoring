using IntranetRequestHandler.ContentPages.ICT.Monitoring.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Telerik.Web.UI;
using Wenona.Common;

namespace IntranetRequestHandler.ContentPages.ICT.Monitoring
{
    public partial class Default : System.Web.UI.Page
    {
        #region Variables
        protected CoreProcessesDataDataContext coreProcessesDataDataContext = new CoreProcessesDataDataContext(Constants.CoreProcessesConnectionString);
        protected List<uvSupportTicketsCurrent> uvsupportTicketsCurrents;
        protected int ticketsTotal;
        protected int ticketsNew;
        protected int ticketsStalled;
        protected string name;
        protected int number;
        protected Boolean hasData;
        protected List<ChartSummary> chartSummaries;
        #endregion

        #region ViewState
        protected Enums.Panels VisiblePanel
        {
            get { return (ViewState["VisiblePanel"] != null) ? (Enums.Panels)ViewState["VisiblePanel"] : Enums.Panels.PanelOne; }
            set { ViewState["VisiblePanel"] = (Enums.Panels)value; }
        }
        #endregion

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack) ShowData();
        }

        /// <summary>
        /// show data and switch between panels
        /// </summary>
        protected void ShowData()
        {
            HideAllPanels();

            switch (VisiblePanel)
            {
                case Enums.Panels.PanelOne:
                    ShowPanelOne();
                    VisiblePanel = Enums.Panels.PanelTwo;
                    break;
                case Enums.Panels.PanelTwo:
                    ShowPanelTwo();
                    VisiblePanel = Enums.Panels.PanelThree;
                    break;
                case Enums.Panels.PanelThree:
                    ShowPanelThree();
                    VisiblePanel = Enums.Panels.PanelFour;
                    break;
                case Enums.Panels.PanelFour:
                    ShowPanelFour();
                    VisiblePanel = Enums.Panels.PanelFive;
                    break;
                case Enums.Panels.PanelFive:
                    ShowPanelFive();
                    VisiblePanel = Enums.Panels.PanelOne;
                    break;
            }
        }

        /// <summary>
        /// show tickets summary
        /// </summary>
        public void ShowPanelOne()
        {
            #region Setup
            panelOne.Visible = true;
            uvsupportTicketsCurrents = coreProcessesDataDataContext.uvSupportTicketsCurrents.ToList();

            ticketsTotal = uvsupportTicketsCurrents.GroupBy(x => x.SupportTicketID).Count();
            ticketsNew = uvsupportTicketsCurrents.Where(x => x.UserID == null).Count();
            ticketsStalled = uvsupportTicketsCurrents.Where(x => x.LastUpdatedDate < DateTime.Now.AddDays(-7)).Count();
            #endregion

            #region Tickts Information
            lblTicketsTotal.Text = ticketsTotal.ToString();
            lblTicketsNewTotal.Text = ticketsNew.ToString();
            lblTicketsStalledTotal.Text = ticketsStalled.ToString();

            radRadialGaugeTotal.Pointer.Value = (ticketsTotal <= radRadialGaugeTotal.Scale.Max) ? ticketsTotal : radRadialGaugeTotal.Scale.Max;
            radRadialGaugeNew.Pointer.Value = (ticketsNew <= radRadialGaugeNew.Scale.Max) ? ticketsNew : radRadialGaugeNew.Scale.Max;
            radRadialGaugeStalled.Pointer.Value = (ticketsStalled <= radRadialGaugeStalled.Scale.Max) ? ticketsStalled : radRadialGaugeStalled.Scale.Max;
            #endregion

            #region Staff Tickets Information
            radGridStaffTickets.DataSource = (from vustc in uvsupportTicketsCurrents
                                              where vustc.UserID != null
                                              group vustc by new { vustc.Surname, vustc.GivenName } into vstg
                                              select new StaffTicketInfo()
                                              {
                                                  Technician = vstg.Key.GivenName + " " + vstg.Key.Surname,
                                                  CurrentNumberOfTickets = vstg.Count()
                                              }).OrderBy(x => x.Technician).ToList();
            radGridStaffTickets.DataBind();
            #endregion

            lblPanelName.Text = string.Empty;
        }

        /// <summary>
        /// show new and old tickets
        /// </summary>
        public void ShowPanelTwo()
        {
            panelTwo.Visible = true;

            #region New Tickets
            uvsupportTicketsCurrents = coreProcessesDataDataContext.uvSupportTicketsCurrents.ToList();

            radGridNewTickets.DataSource = ConvertTicketInfo(uvsupportTicketsCurrents.OrderByDescending(y => y.CreatedDate).Take(7).ToList());
            radGridNewTickets.DataBind();
            #endregion

            #region Old Tickets
            radGridOldTickets.DataSource = ConvertTicketInfo(uvsupportTicketsCurrents.OrderBy(y => y.CreatedDate).Take(5).ToList());
            radGridOldTickets.DataBind();
            #endregion

            lblPanelName.Text = "Tickets";
        }

        /// <summary>
        /// display repairs
        /// </summary>
        protected void ShowPanelThree()
        {
            panelThree.Visible = true;

            radGridRepairs.DataSource = (from vr in coreProcessesDataDataContext.vRepairs
                                         join vauc in coreProcessesDataDataContext.vAssetUseCurrents on vr.AssetID equals vauc.AssetID
                                         join vau in coreProcessesDataDataContext.vAssetUses on vauc.AssetUseID equals vau.AssetUseID
                                         where vr.CustomerCollectedDate == null &&
                                            vr.LoggedDate < DateTime.Today.AddDays(-10)
                                         orderby vr.LoggedDate
                                         select new RepairInfo()
                                         {
                                             Model = ShortenString(vr.Model, 20),
                                             Name = ShortenName(vr.GivenName, vr.Surname),
                                             Location = ShortenString((vau.SiteName + ' ' + vau.LocationName), 10),
                                             EquipmentType = ShortenString(vr.EquipmentType, 10),
                                             LoggedDate = GetElapsedTime(vr.LoggedDate)
                                         }).Take(10).ToList();
            radGridRepairs.DataBind();

            lblPanelName.Text = "Repairs";
        }

        /// <summary>
        /// display loans
        /// </summary>
        protected void ShowPanelFour()
        {
            panelFour.Visible = true;

            radGridLoans.DataSource = (from vl in coreProcessesDataDataContext.vLoans
                                       where vl.ReturnedDate == null &&
                                         vl.StartDate.AddDays(vl.Days) < DateTime.Today
                                       select new LoanInfo()
                                       {
                                           Name = ShortenName(vl.GivenName, vl.Surname),
                                           Model = ShortenString(vl.Model, 15),
                                           EquipmentType = vl.EquipmentType,
                                           DueDate = vl.StartDate.AddDays(vl.Days).ToShortDateString(),
                                           Overdue = GetElapsedTime(vl.StartDate)
                                       }).Take(10).ToList();
            radGridLoans.DataBind();

            lblPanelName.Text = "Overdue Loans";
        }

        /// <summary>
        /// display repairs and loans charts
        /// </summary>
        protected void ShowPanelFive()
        {
            panelFive.Visible = true;

            #region Repair Chart
            chartSummaries = (from vr in coreProcessesDataDataContext.vRepairs
                              where vr.CustomerCollectedDate == null &&
                              vr.LoggedDate < DateTime.Now.AddDays(-10)
                              group vr by vr.EquipmentType into vrg
                              select new ChartSummary()
                              {
                                  Field = vrg.Key,
                                  Count = vrg.Count()
                              }).OrderBy(x => x.Count).ToList();

            ShowChart(radHtmlChartRepair, chartSummaries, pnlChartRepairNoData);
            #endregion

            #region Loans
            chartSummaries = (from vl in coreProcessesDataDataContext.vLoans
                              where vl.ReturnedDate == null &&
                                  vl.StartDate.AddDays(vl.Days) < DateTime.Today &&
                                  vl.EquipmentType != null
                              group vl by vl.EquipmentType into vrg
                              select new ChartSummary()
                              {
                                  Field = vrg.Key,
                                  Count = vrg.Count()
                              }).OrderBy(x => x.Count).ToList();

            ShowChart(radHtmlChartLoans, chartSummaries, pnlChartLoansNoData);
            #endregion
        }

        /// <summary>
        /// display data in chart
        /// </summary>
        /// <param name="radHtmlChart">chart to display</param>
        /// <param name="data">data source of chart</param>
        /// <param name="noDataPanel">panel to display when no data is available</param>
        protected void ShowChart(RadHtmlChart radHtmlChart, List<ChartSummary> data, Panel noDataPanel)
        {
            hasData = (data != null & data.Count > 0);

            if (hasData)
            {
                radHtmlChart.DataSource = data;
                radHtmlChart.DataBind();
            }

            radHtmlChart.Visible = hasData;
            noDataPanel.Visible = !hasData;
        }

        /// <summary>
        /// hide all panels
        /// </summary>
        public void HideAllPanels()
        {
            panelOne.Visible = false;
            panelTwo.Visible = false;
            panelThree.Visible = false;
            panelFour.Visible = false;
            panelFive.Visible = false;
        }

        /// <summary>
        /// convert ticket information from uvSupportTicketsCurrent table to
        /// data to be displayed in new and old ticket radgrids
        /// </summary>
        /// <param name="tickets"></param>
        /// <returns></returns>
        protected List<TicketInfo> ConvertTicketInfo(List<uvSupportTicketsCurrent> tickets)
        {
            return (from vst in tickets
                    select new TicketInfo()
                    {
                        Requestor = ShortenName(vst.RequestorGivenName, vst.RequestorSurname),
                        Technician = ShortenName(vst.GivenName, vst.Surname),
                        CreatedDate = vst.CreatedDate.ToString(),
                        LastUpdatedDate = (vst.LastUpdatedDate != null) ? GetElapsedTime(Convert.ToDateTime(vst.LastUpdatedDate)) : string.Empty,
                        Name = ShortenString(vst.Name, 20)
                    }).ToList();
        }

        /// <summary>
        /// run timer to switch between panels
        /// </summary>
        protected void timer_Tick(object sender, EventArgs e)
        {
            ShowData();
        }

        /// <summary>
        /// get elapsed time by comparing the time with current time
        /// </summary>
        /// <param name="value">time value</param>
        protected string GetElapsedTime(DateTime value)
        {
            if (DateTime.Now.Year != value.Year)
            {
                return FormatElapsedTime((DateTime.Now.Year - value.Year), "Year");
            }
            else if (DateTime.Now.Month != value.Month)
            {
                return FormatElapsedTime((DateTime.Now.Month - value.Month), "Month");
            }
            else if (DateTime.Now.Day != value.Day)
            {
                return FormatElapsedTime((DateTime.Now.Day - value.Day), "Day");
            }
            else if (DateTime.Now.Hour != value.Hour)
            {
                return FormatElapsedTime((DateTime.Now.Hour - value.Hour), "Hour");
            }
            else if (DateTime.Now.Minute != value.Minute)
            {
                return FormatElapsedTime((DateTime.Now.Minute - value.Minute), "Minute");
            }

            return string.Empty;
        }

        /// <summary>
        /// get time and type and return formatted string based on time and type
        /// </summary>
        /// <param name="time">number that show value</param>
        /// <param name="type">type of time(year, month, day, hour, minute)</param>
        /// <returns></returns>
        protected string FormatElapsedTime(int time, string type)
        {
            return (time > 1) ? time + " " + type + "s" : time + " " + type;
        }

        /// <summary>
        /// shorten string lenght
        /// </summary>
        /// <param name="name">string to shorten</param>
        /// <param name="lenght">lenght of string</param>
        /// <returns></returns>
        protected string ShortenString(string name, int lenght)
        {
            return (!string.IsNullOrEmpty(name) && name.Length > lenght) ? (name.Substring(0, lenght) + "...") : name;
        }

        /// <summary>
        /// display preferred name and surname in abbreviated form
        /// </summary>
        /// <param name="preferred">preferred name</param>
        /// <param name="surname">surname</param>
        /// <returns></returns>
        protected string ShortenName(string preferred, string surname)
        {
            preferred = (!string.IsNullOrEmpty(preferred)) ? preferred.Substring(0, 1).ToUpper() + ". " : string.Empty;
            surname = (!string.IsNullOrEmpty(surname)) ? surname : string.Empty;
            name = preferred + surname.ToString();

            return ShortenString(name, 10);
        }
    }
}