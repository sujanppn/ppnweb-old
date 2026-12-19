using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.HitterHandicap;
using System.Threading.Tasks;
using System.Linq;
using System.Collections.Generic;
using System.Data.SqlClient;
using System;
using static PPN.Entities.StoredProcedures.Models.HitterHandicap.HitterHandicapTTModel;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models;
using System.Web.Configuration;

namespace PPN.Service.HitterHandicap
{
    public interface IHitterHandicapService
    {
        Task<HHSingleDataSaveOutputModel> SingleDataSave(HHSingleDataSaveModel model);
        Task<HHGetOutputModel> HitterHandicapGet(HHGetModel model);
        Task<HHRetakeSaveOutputModel> HitterHandicapRetakeSave(HHRetakeSaveModel model);
        Task<HHRetakeGetOutputModel> HitterHandicapRetakeGet(HHRetakeGetModel model);
        Task<List<HHNotCompletedUserListModel>> HitterHandicapNotCompletedUserList(long eventMetaId, int requestingUserId = 0);
        Task<string> HitterHandicapBulkUpdate(HHBlukUpdateModel model);
        Task<Tuple<List<HitterHandicapEventOutPutModel>, Pagination>> HitterHandicapEventList(EventListGetInputModel model);
        Task<HHPlayerListGetOutputModel> HitterHandicapPlayerListGet(PlayerListGetInputModel model);
        //Task<HHCanExecuteModel> HHCanExecute(long eventMetaId, int requestingUserId = 0);
    }


    public class HitterHandicapService : IHitterHandicapService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        public HitterHandicapService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        public async Task<HHSingleDataSaveOutputModel> SingleDataSave(HHSingleDataSaveModel model)
        {
            var sp = new StoredProc<HHSingleDataSaveModel>(typeof(HHSingleDataSaveOutputModel)).HasName("[sp.HitterHandicap.SingleData.Save]");
            var result = await _ppnStoredProcs.ExecSpAsync(sp, model);
            return result.ToList<HHSingleDataSaveOutputModel>().FirstOrDefault();
        }

        public async Task<HHGetOutputModel> HitterHandicapGet(HHGetModel model)
        {
            var sp = new StoredProc<HHGetModel>(typeof(HHRoundModel), typeof(HHRoundSummaryModel), typeof(HHReTakeDateOutputModel),typeof(UserProfileSummaryCommon)).HasName("[sp.HitterHandicap.GET]");
            var result = await _ppnStoredProcs.ExecSpAsync(sp, model);
            var output = new HHGetOutputModel
            {
                Round = result.ToList<HHRoundModel>(),
                Summary = result.ToList<HHRoundSummaryModel>(),
                ReTakeDateModel = result.ToList<HHReTakeDateOutputModel>().FirstOrDefault()
            };
            if(model.IncludeProfile==true)
            {
                if (result.ToList<UserProfileSummaryCommon>() != null)
                    output.Profile = result.ToList<UserProfileSummaryCommon>().FirstOrDefault();
                if (string.IsNullOrEmpty(output.Profile.UserProfileImage))
                    output.Profile.UserProfileImage = WebConfigurationManager.AppSettings["ApiURL"] + "/UserProfile/defaultuser.jpg";
            }
            return output;
        }

        public async Task<HHRetakeSaveOutputModel> HitterHandicapRetakeSave(HHRetakeSaveModel model)
        {
            var sp = new StoredProc<HHRetakeSaveModel>(typeof(HHRetakeSaveOutputModel)).HasName("[sp.HitterHandicapRetake.Save]");
            var result = await _ppnStoredProcs.ExecSpAsync(sp, model);
            return result.ToList<HHRetakeSaveOutputModel>().FirstOrDefault();
        }

        public async Task<string> HitterHandicapBulkUpdate(HHBlukUpdateModel model)
        {
            try
            {
                var sp = new StoredProc<HHBlukUpdateModel>().HasName("[sp.HitterHandicap.BulkInsert]");
                var result = await _ppnStoredProcs.ExecSpAsync(sp, model);
                return "Ok";
            }
            catch (Exception ex)
            {
                return ex.Message;
            }
        }

        public async Task<Tuple<List<HitterHandicapEventOutPutModel>, Pagination>> HitterHandicapEventList(EventListGetInputModel model)
        {
            var spUserLibraryList = new StoredProc<EventListGetInputModel>(typeof(HitterHandicapEventOutPutModel), typeof(Pagination)).HasName("[SP.HitterHandicapEvent.Getlist]");
            var data = await _ppnStoredProcs.ExecSpAsync(spUserLibraryList, model);
            var paginationList = data.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            return new Tuple<List<HitterHandicapEventOutPutModel>, Pagination>(data.ToList<HitterHandicapEventOutPutModel>(), paginationItm);
        }

        public async Task<List<HHNotCompletedUserListModel>> HitterHandicapNotCompletedUserList(long eventMetaId, int requestingUserId = 0)
        {
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
            p[1] = new SqlParameter("@EventMetaId", eventMetaId);
            var sp = new StoredProc("[sp.HitterHandicap.NotCompleted.UserList]", typeof(HHNotCompletedUserListModel));
            var rl = await _ppnStoredProcs.ExecSpAsync(sp, p);
            return rl.ToList<HHNotCompletedUserListModel>();
        }

        //public async Task<HHCanExecuteModel> HHCanExecute(long eventMetaId, int requestingUserId = 0)
        //{
        //    var p = new SqlParameter[2];
        //    p[0] = new SqlParameter("@RequestingUserId", requestingUserId);
        //    p[1] = new SqlParameter("@EventMetaId", eventMetaId);
        //    var sp = new StoredProc("[sp.HHCanExecute.get]", typeof(HHCanExecuteModel));
        //    var rl = await _ppnStoredProcs.ExecSpAsync(sp, p);
        //    return rl.ToList<HHCanExecuteModel>().FirstOrDefault();
        //}



        public async Task<HHRetakeGetOutputModel> HitterHandicapRetakeGet(HHRetakeGetModel model)
        {
            var sp = new StoredProc<HHRetakeGetModel>(typeof(HHRetakeGetOutput)).HasName("[sp.HitterHandicapRetake.GET]");
            var result = await _ppnStoredProcs.ExecSpAsync(sp, model);
            var output = new HHRetakeGetOutputModel
            {
                HHRetakeGet = result.ToList<HHRetakeGetOutput>()
            };
            return output;
        }
        public async Task<HHPlayerListGetOutputModel> HitterHandicapPlayerListGet(PlayerListGetInputModel model)
        {
            var sp = new StoredProc<PlayerListGetInputModel>(typeof(HHPlayerListOutputModel), typeof(HHReTakeDateOutputModel), typeof(Pagination)).HasName("[Rep.HitterHandicap.PlayerList]");
            var result = await _ppnStoredProcs.ExecSpAsync(sp, model);
            var output = new HHPlayerListGetOutputModel
            {
                HHPlayerList = result.ToList<HHPlayerListOutputModel>(),
                Pagination = result.ToList<Pagination>().FirstOrDefault(),
                ReTakeDate = result.ToList<HHReTakeDateOutputModel>().FirstOrDefault()
            };
            return output;
        }

    }
}
