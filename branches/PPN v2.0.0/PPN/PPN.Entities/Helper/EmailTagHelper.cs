using System;
using System.Collections.Generic;
using System.Linq;

namespace PPN.Entities.Helper
{
    public class EmailTagHelper
    {
        public static string ReplaceAllEmailTags(string input)
        {
            return GetEmailTags().Aggregate(input, (current, item) => current.Replace(item, ""));
        }

        public static List<string> GetEmailTags()
        {
            var data = new List<string> { "%WebURL%", "%User%", "%OrganizationName%", "%TokenGuid%", "%SeasonTeam%" };
            return data;
        }
    }

    public class YoutubeHelper
    {
        public static string GetYouTubeThumbnail(string youtubeUrl)
        {
            var youTubeThumb = string.Empty;
            if (youtubeUrl == "" || !youtubeUrl.Contains("youtu"))
                return "";

            if (youtubeUrl.IndexOf("=", StringComparison.Ordinal) > 0)
            {
                youTubeThumb = youtubeUrl.Split('=')[1];
            }
            else if (youtubeUrl.IndexOf("/v/", StringComparison.Ordinal) > 0)
            {
                string strVideoCode = youtubeUrl.Substring(youtubeUrl.IndexOf("/v/", StringComparison.Ordinal) + 3);
                int ind = strVideoCode.IndexOf("?", StringComparison.Ordinal);
                youTubeThumb = strVideoCode.Substring(0, ind == -1 ? strVideoCode.Length : ind);
            }
            else if (youtubeUrl.IndexOf('/') < 6)
            {
                youTubeThumb = youtubeUrl.Split('/')[3];
            }
            else if (youtubeUrl.IndexOf('/') > 6)
            {
                youTubeThumb = youtubeUrl.Split('/')[1];
            }

            if(string.IsNullOrEmpty(youTubeThumb) && youtubeUrl.Contains("youtu.be/"))
            {
                int pFrom = youtubeUrl.IndexOf("youtu.be/") + "youtu.be/".Length;
                int pTo = youtubeUrl.LastIndexOf("&");
                if (pTo == -1)
                {
                    pTo = youtubeUrl.Length - pFrom;
                    youTubeThumb = youtubeUrl.Substring(pFrom, pTo);
                }
                else if (pTo > 0)
                {
                    youTubeThumb = youtubeUrl.Substring(pFrom, pTo - pFrom);
                }
            }

            if (youTubeThumb.Contains("&feature"))
                youTubeThumb = youTubeThumb.Replace("&feature", string.Empty);

            if (youTubeThumb.Contains("desktop&"))
                youTubeThumb = youtubeUrl.Substring(youtubeUrl.LastIndexOf("=") + 1);

            if (youTubeThumb.Contains("&t"))
                youTubeThumb = youTubeThumb.Replace("&t", string.Empty);

            if (string.IsNullOrEmpty(youTubeThumb))
                return "";

            return "https://img.youtube.com/vi/" + youTubeThumb + "/mqdefault.jpg";
        }
    }


}
