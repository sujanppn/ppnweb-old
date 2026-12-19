using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Helper;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models.Library;
using PPN.Entities.StoredProcedures.Models.Lookup;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;

namespace PPN.Service.User
{
    public interface IUserLibraryService : IService<UserLibrary>
    {
        IEnumerable<UserLibrary> GetUserLibraryFiles(int userId);
        IEnumerable<UserLibrary> GetUserPublicLibraryFiles(int userId);
        IEnumerable<UserLibrary> GetUserProfileLibraryFiles(int userId);
        IEnumerable<UserLibrary> GetUserLibraryProfileVideos(int userId, int sportsId = 0, string rootUrl = "");


        IEnumerable<UserLibrary> GetUserLibraryProfileImages(int userId, int sportsId = 0, string rootUrl = "");
        UserLibrary GetUserLibraryFileById(int fileId);

        Guid SaveUserLibraryFile(UserLibrary model);

        string GetLibraryFileDocByCode(string code, int userId);

        UserLibrary GetUserLibraryFileByGuid(Guid guid);
        IEnumerable<UserLibrary> GetUserLibraryProfileVideosV2(ProfileImageVideo_SpInputModel model);
        IEnumerable<UserLibrary> GetUserLibraryProfileImagesV2(ProfileImageVideo_SpInputModel model);

        CoachSpaceModel GetCoachSpace(int? userId = 0);
        object GetVideoCategory(VideoCategoryModel model);
        Tuple<IEnumerable<UserLibraryVideoListOutputModel>, Pagination> UserLibraryVideoGetList(UserLibraryGetInputModel model);
        void GetSportsIdAndNameOfOrganization(int? orgId, ref int getSportsId, ref string orgName);

    }

    public class UserLibraryService : Service<UserLibrary>, IUserLibraryService
    {

        private readonly PPNContextSp _ppnStoredProcs;

        public UserLibraryService(IRepositoryAsync<UserLibrary> repository)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public IEnumerable<UserLibrary> GetUserLibraryFiles(int userId)
        {
            return this.Query(x => x.UserId == userId && x.DeletedDate == null).Select();
        }
        public IEnumerable<UserLibrary> GetUserLibraryProfileVideos(int userId, int sportsId = 0, string rootUrl = "")
        {
            if (sportsId > 0)
            {
                var data = this.Query(x => x.UserId == userId && x.DeletedDate == null && x.FileType == "V" && x.IsPublic && x.ShowInProfile && x.SportsId == sportsId).Select()
                    .OrderByDescending(x => x.IsPrimary)
                    .ThenByDescending(x => x.CreatedDate);

                var temp = new List<UserLibrary>();
                foreach (var item in data)
                {
                    if (!string.IsNullOrEmpty(item.FilePath))
                    {
                        item.FilePath = item.FilePath.Replace("~", "");
                        item.FilePath = rootUrl + item.FilePath;
                        if (!string.IsNullOrEmpty(item.ThumbnailPath))
                            item.ThumbnailPath = rootUrl + item.ThumbnailPath;
                    }
                    if (item.IsUrl == null)
                        item.IsUrl = false;
                    if (item.IsUrl == true)
                    {
                        item.ThumbnailPath = YoutubeHelper.GetYouTubeThumbnail(item.FileUrl);

                    }
                    temp.Add(item);
                }
                return temp;
            }

            return null;
            //return this.Query(x => x.UserId == userId && x.DeletedDate == null && x.FileType == "V" && x.IsPublic && x.ShowInProfile).Select().OrderByDescending(x => x.IsPrimary).ThenByDescending(x => x.UpdatedDate);
        }

        public IEnumerable<UserLibrary> GetUserLibraryProfileVideosV2(ProfileImageVideo_SpInputModel model)
        {
            if (model.SportsId > 0)
            {
                var data = this.Query(x => x.UserId == model.UserId && x.DeletedDate == null && x.FileType == "V" && x.IsPublic && x.ShowInProfile && x.SportsId == model.SportsId).Select().OrderByDescending(x => x.IsPrimary).ThenByDescending(x => x.CreatedDate)
                    .Skip((model.PageNumber - 1) * model.PageSize).Take(model.PageSize);
                var temp = new List<UserLibrary>();
                foreach (var item in data)
                {
                    if (!string.IsNullOrEmpty(item.FilePath))
                    {
                        item.FilePath = item.FilePath.Replace("~", "");
                        item.FilePath = model.RootUrl + item.FilePath;
                        if (!string.IsNullOrEmpty(item.ThumbnailPath))
                            item.ThumbnailPath = model.RootUrl + item.ThumbnailPath;
                    }
                    if (item.IsUrl == null)
                        item.IsUrl = false;
                    if (item.IsUrl == true)
                    {
                        item.ThumbnailPath = YoutubeHelper.GetYouTubeThumbnail(item.FileUrl);

                    }
                    temp.Add(item);
                }
                return temp;
            }


            return null;
            //return this.Query(x => x.UserId == userId && x.DeletedDate == null && x.FileType == "V" && x.IsPublic && x.ShowInProfile).Select().OrderByDescending(x => x.IsPrimary).ThenByDescending(x => x.UpdatedDate);
        }


        public IEnumerable<UserLibrary> GetUserLibraryProfileImages(int userId, int sportsId = 0, string rootUrl = "")
        {
            if (sportsId > 0)
            {
                var data = this.Query(x => x.UserId == userId && x.DeletedDate == null && x.FileType == "I" && x.IsPublic && x.ShowInProfile).Select().OrderByDescending(x => x.IsPrimary == true).ThenByDescending(x => x.CreatedDate);
                var temp = new List<UserLibrary>();
                foreach (var item in data)
                {
                    if (!string.IsNullOrEmpty(item.FilePath))
                    {
                        item.FilePath = item.FilePath.Replace("~", "");
                        item.FilePath = rootUrl + item.FilePath;
                    }
                    // item.FilePath = item.FilePath.Replace("~", rootUrl);
                    temp.Add(item);

                }
                return temp;
            }
            return null;
        }

        public IEnumerable<UserLibrary> GetUserLibraryProfileImagesV2(ProfileImageVideo_SpInputModel model)
        {
            if (model.SportsId > 0)
            {
                var data = this.Query(x => x.UserId == model.UserId && x.DeletedDate == null && x.FileType == "I" && x.IsPublic && x.ShowInProfile && x.SportsId == model.SportsId).Select().OrderByDescending(x => x.IsPrimary).ThenByDescending(x => x.CreatedDate)
                    .Skip((model.PageNumber - 1) * model.PageSize).Take(model.PageSize);
                var temp = new List<UserLibrary>();
                foreach (var item in data)
                {
                    if (!string.IsNullOrEmpty(item.FilePath))
                    {
                        item.FilePath = item.FilePath.Replace("~", "");
                        item.FilePath = model.RootUrl + item.FilePath;
                    }
                    // item.FilePath = item.FilePath.Replace("~", rootUrl);
                    temp.Add(item);

                }
                return temp;
            }
            return null;
        }

        public IEnumerable<UserLibrary> GetUserPublicLibraryFiles(int userId)
        {
            return this.GetUserLibraryFiles(userId).Where(x => x.IsPublic);
        }

        public IEnumerable<UserLibrary> GetUserProfileLibraryFiles(int userId)
        {
            return this.GetUserLibraryFiles(userId).Where(x => x.ShowInProfile);
        }

        public UserLibrary GetUserLibraryFileById(int fileId)
        {
            return this.Query(x => x.UserLibraryId == fileId).Select().FirstOrDefault();
        }

        public Guid SaveUserLibraryFile(UserLibrary model)
        {
            if (model.UserLibraryId == 0)
            {
                this.Insert(model);
            }
            else
            {
                this.Update(model);
            }
            return model.FileGuid;
        }

        private UserLibrary GetFileByCode(string code)
        {
            Guid codeGuid = new Guid();
            if (Guid.TryParse(code, out codeGuid))
                return this.Query(x => x.FileGuid == codeGuid && x.DeletedDate == null).Select().FirstOrDefault();
            else
                return null;
        }
        public string GetLibraryFileDocByCode(string code, int userId)
        {
            if (!HasReadPermission(code, userId))
            {
                return string.Empty;
            }

            var libFile = this.GetFileByCode(code);
            if (libFile != null)
                return libFile.FilePath;
            else
                return string.Empty;
        }
        public UserLibrary GetUserLibraryFileByGuid(Guid guid)
        {
            return this.Query(x => x.FileGuid == guid).Select().FirstOrDefault();
        }

        private bool HasReadPermission(string code, int userId)
        {
            bool hasPermission = false;
            var fileObj = this.GetFileByCode(code);
            if (fileObj.IsPublic)
            {
                hasPermission = true;
            }
            else if (fileObj.UserId == userId)
            {
                hasPermission = true;
            }
            return hasPermission;
        }

       
        public CoachSpaceModel GetCoachSpace(int? userId)
        {
            var spGetOrgUsers = new StoredProc("[sp.SpaceCalculation.coach]", typeof(CoachSpaceModel));
            var p = new System.Data.SqlClient.SqlParameter[1];
            p[0] = new System.Data.SqlClient.SqlParameter("@RequestingUserId", userId);
            var rl = _ppnStoredProcs.ExecSp(spGetOrgUsers, p);
            var result = rl.ToList<CoachSpaceModel>().FirstOrDefault();
            return result;
        }

        public object GetVideoCategory(VideoCategoryModel model)
        {
            var spFileCategory = new StoredProc("[sp.FileCategory.GetList]", typeof(FileCategoryListModel));
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@RequestingUserId", model.RequestingUserId);
            p[1] = new System.Data.SqlClient.SqlParameter("@OrganizationId", model.OrganizationId);
            p[2] = new System.Data.SqlClient.SqlParameter("@SportsId", model.SportsId); 
            var rl = _ppnStoredProcs.ExecSp(spFileCategory, p);
            var result = rl.ToList<FileCategoryListModel>();
            return result;
        }
        //sp.UserLibrary.GetList
        public Tuple<IEnumerable<UserLibraryVideoListOutputModel>, Pagination> UserLibraryVideoGetList(UserLibraryGetInputModel model)
        {
            var spUserLibraryList = new StoredProc<UserLibraryGetInputModel>(typeof(UserLibraryVideoListOutputModel), typeof(Pagination)).HasName("[sp.UserLibrary.GetList]");
            var data = _ppnStoredProcs.ExecSp(spUserLibraryList, model); // 240 = timeout

            var paginationList = data.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            return new Tuple<IEnumerable<UserLibraryVideoListOutputModel>, Pagination>(data.ToList<UserLibraryVideoListOutputModel>(), paginationItm);
        }


        public void GetSportsIdAndNameOfOrganization(int? orgId, ref int getSportsId, ref string orgName)
        {
            var eventFeeSp = new StoredProc("[sp.GetSportsIdofOrg]");
            var p = new System.Data.SqlClient.SqlParameter[3];
            p[0] = new System.Data.SqlClient.SqlParameter("@OrgId", orgId);
            p[1] = new System.Data.SqlClient.SqlParameter("@SportsId", SqlDbType.Int) { Direction = ParameterDirection.Output };
            p[2] = new System.Data.SqlClient.SqlParameter("@OrganizationName", SqlDbType.NVarChar, 8000) { Direction = ParameterDirection.Output };

            _ppnStoredProcs.ExecSp(eventFeeSp, p);
            getSportsId =  int.Parse(p[1].Value.ToString());
            orgName = p[2].Value.ToString();
        }

    }
}
