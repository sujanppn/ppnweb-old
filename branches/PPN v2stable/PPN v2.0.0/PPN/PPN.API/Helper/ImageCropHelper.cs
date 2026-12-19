using Newtonsoft.Json;
using Simple.ImageResizer.MvcExtensions;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Hosting;

namespace PPN.API.Helper
{
    public class ImageCropHelper
    {
        public static ImageResult GetImages(string filename, int w = 0, int h = 0)
        {
            string actualFileName = filename.Replace(CommonHelper.GetApiRootUrl(), "");
            string filepath = Path.Combine(HttpContext.Current.Server.MapPath("~" + actualFileName));

            var size = GetImageDefaultSize(w, h);
            var imageResult = new ImageResult(filepath, size.Width, size.Height);
            return imageResult;
        }
        public static List<ImageSize> GetAllImageSize()
        {
            var json = File.ReadAllText(HostingEnvironment.MapPath(@"~/App_Settings/imageSize.json"));
            var items = JsonConvert.DeserializeObject<List<ImageSize>>(json);
            return items;

        }
        public static ImageSize GetImageDefaultSize(int w = 0, int h = 0)
        {
            if (w <= 0 && h <= 0)
            {
                return new ImageSize();
            }
            List<ImageSize> items = GetAllImageSize();
            var matchItem = items.Where(x => x.Height == h && x.Width == w).FirstOrDefault();
            if (matchItem != null)
                return matchItem;
            try
            {
                int orderSum = w + h;
                var bestMatch = (from item in items
                                 where item.Width >= w
                                 where item.Height >= h
                                 let itemSum = item.Width + item.Height
                                 let difference = Math.Abs(orderSum - itemSum)
                                 orderby difference
                                 select item).FirstOrDefault();
                return bestMatch;
            }
            catch (Exception ex)
            {
                return items.FirstOrDefault();
            }
        }
        public static void DeletImages(string filePath)
        {
            string fileName = Path.GetFileName(filePath);
            filePath = filePath.Replace(CommonHelper.GetApiRootUrl(), "");
            string fileToDelete = Path.Combine(HttpContext.Current.Server.MapPath("~" + filePath));
            List<ImageSize> imageSizeList = GetAllImageSize();

            if (File.Exists(fileToDelete))
            {
                File.Delete(fileToDelete);
            }

            string otherPaths = fileToDelete.Replace(fileName, "");
            foreach (var file in imageSizeList)
            {
                fileToDelete = string.Format("{0}resized\\{1}x{2}\\{3}", otherPaths, file.Width, file.Height, fileName);
                if (File.Exists(fileToDelete))
                {
                    File.Delete(fileToDelete);
                }
            }
        }
        public class ImageSize
        {
            public int Height { get; set; }
            public int Width { get; set; }
        }
    }
}