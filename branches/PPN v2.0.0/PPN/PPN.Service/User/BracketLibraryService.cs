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
    public interface IBracketLibraryService : IService<BracketLibrary>
    {

        Guid SaveBracketLibraryFile(BracketLibrary model);
        BracketLibrary GetBracketLibraryFileById(int fileId);
        IEnumerable<BracketLibrary> GetBracketLibraryImages(int seasonId, string rootUrl = "");

    }

    public class BracketLibraryService : Service<BracketLibrary>, IBracketLibraryService
    {

        private readonly PPNContextSp _ppnStoredProcs;

        public BracketLibraryService(IRepositoryAsync<BracketLibrary> repository)
            : base(repository)
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public BracketLibrary GetBracketLibraryFileById(int fileId)
        {
            return this.Query(x => x.BracketLibraryId == fileId).Select().FirstOrDefault();
        }

        public Guid SaveBracketLibraryFile(BracketLibrary model)
        {
            if (model.BracketLibraryId == 0)
            {
                this.Insert(model);
            }
            else
            {
                this.Update(model);
            }
            return model.FileGuid;
        }

        public IEnumerable<BracketLibrary> GetBracketLibraryImages(int seasonId, string rootUrl = "")
        {
            if (seasonId > 0)
            {
                var data = this.Query(x => x.SeasonId == seasonId && x.DeletedDate == null && x.FileType == "I").Select().OrderByDescending(x => x.CreatedDate);
                var temp = new List<BracketLibrary>();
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
    }
}
