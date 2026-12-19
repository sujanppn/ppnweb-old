using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Hosting;

namespace PPN.Web.Helper
{

    public abstract class WebLogWriter
    {
        public static void WriteLogToFile(string fileName, string customText = "")
        {
            string filePath = string.Format("{0}{1}", HostingEnvironment.ApplicationPhysicalPath, fileName);
            try
            {
                if (!File.Exists(filePath))
                {
                    FileStream aFile = new FileStream(filePath, FileMode.Create, FileAccess.Write);
                    StreamWriter sw = new StreamWriter(aFile);
                    if (!string.IsNullOrEmpty(customText))
                    {
                        sw.WriteLine(customText);
                    }
                    else
                    {
                        sw.WriteLine("File created on {0}", DateTime.UtcNow);
                    }
                    sw.Close();
                    aFile.Close();
                }
                else if (File.Exists(filePath))
                {
                    string oldText = File.ReadAllText(filePath);
                    FileStream fs = new FileStream(filePath, FileMode.Open);
                    fs.SetLength(0);
                    fs.Close();

                    FileStream aFile = new FileStream(filePath, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.ReadWrite);
                    StreamWriter sw = new StreamWriter(aFile);
                    if (!string.IsNullOrEmpty(customText))
                    {
                        sw.WriteLine(customText);
                    }
                    else
                    {
                        sw.WriteLine("Please provide custom text to display.");
                    }
                    sw.WriteLine(oldText);
                    sw.Close();
                    aFile.Close();
                }
            }
            catch
            {

            }
        }
    }
    public class DeviceHelper
    {
        public static bool IsTablet(string userAgent, bool isMobile)
        {
            Regex r = new Regex("ipad|android|android 3.0|android 4.2.2|xoom|sch-i800|playbook|tablet|kindle|nexus");
            bool isTablet = r.IsMatch(userAgent) && isMobile;

            if(isTablet==false)
            {
                if (userAgent.ToLower().Contains("android"))
                {
                    isTablet = true;
                }      
            }

            return isTablet;
        }
    }
}