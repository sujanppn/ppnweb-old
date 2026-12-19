using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;

namespace PPN.API.ViewModelService
{
    public interface IGeneralFileViewModelService
    {
        string GetCopiedFile(string path);

    }
    public class GeneralFileViewModelService : IGeneralFileViewModelService
    {
        public string GetCopiedFile(string filePath)
        {
            var tempFile = string.Empty;
            if (File.Exists(filePath))
	        {
		        var tempFolder = "~/temp";
            
                var tempFileName = Guid.NewGuid() + Path.GetExtension(filePath);
                tempFile = HttpContext.Current.Server.MapPath(Path.Combine(tempFolder, tempFileName));

                var tempDirectory = Path.GetDirectoryName(tempFile);
                if (!Directory.Exists(tempDirectory))
                {
                    Directory.CreateDirectory(tempDirectory);
                }
                File.Copy(filePath, tempFile);
	        }
            return tempFile;
            
        }
    }
}