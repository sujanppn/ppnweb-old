using PPN.API.Helper;
using Simple.ImageResizer.MvcExtensions;
using System.Web.Http;
using System.Web.Mvc;

namespace PPN.API.Controllers
{
    public class ImageCropController : Controller
    {
        [OutputCache(VaryByParam = "*", Duration = 60 * 60 * 24 * 365)]
        public ImageResult Index(string filename, int w = 0, int h = 0)
        {
            return ImageCropHelper.GetImages(filename, w, h);
        }

        public void Delete(string filename)
        {
            ImageCropHelper.DeletImages(filename);
        }
    }
}
