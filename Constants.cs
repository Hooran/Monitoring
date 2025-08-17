using System.Configuration;

namespace IntranetRequestHandler.ContentPages.ICT.Monitoring
{
    public class Constants
    {
        public static string CoreProcessesConnectionString = ConfigurationManager.ConnectionStrings["RepairsInterface.Properties.Settings.CoreProcessesConnectionString"].ConnectionString;
        public static string SynergyOneConnectionString = ConfigurationManager.ConnectionStrings["Wenona.Common.Properties.Settings.SynergyOneConnectionString"].ConnectionString;
        public static string UserIconPath = "../../../Images/User.ico";
    }
}