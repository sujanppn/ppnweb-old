using System;
using System.IO;
using System.Web.Hosting;

namespace PPN.API.Helper
{
    public abstract class LogWriter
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
}