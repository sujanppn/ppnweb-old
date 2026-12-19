using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models.Lookup;
using PPN.Entities.StoredProcedures.Models.Reservation;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;

namespace PPN.Service.Reservation
{
    public interface IStationService
    {
        List<StationTypeSelectListModel> GetStationTypeSelectList(int stationTypeId, bool isAdmin = false);
        void StationTypeUpdate(ref StationTypeSaveInputModel model);
        StationListDisplayModelPagination GetAllStationDetail(StationParamModel model);
        StationDetailDisplayModel GetStationDetail(Int64 stationId);
        void StationUpdate(ref StationSaveInputModel model);
        List<StationTypeSelectListModel> GetStationTypeSelectList(object byId, string searchBy);
    }

    /// <summary>
    /// Station Service for the CRUD operation of StationType and Station.
    /// </summary>
    public class StationService : IStationService
    {
        private readonly PPNContextSp _ppnStoredProcs;
        private readonly StoredProc<StationTypeSaveInputModel> _stationTypeSaveInputModel = new StoredProc<StationTypeSaveInputModel>().HasName("[sp.StationType.Update]");
        private readonly StoredProc<StationSaveInputModel> _stationSaveInputModel = new StoredProc<StationSaveInputModel>().HasName("[sp.Station.Update]");
        //private readonly StoredProc<StationParamModel> _stationListDisplayModel = new StoredProc<StationParamModel>().HasName("[sp.StationList.Get]");

        public StationService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        public List<StationTypeSelectListModel> GetStationTypeSelectList(int stationTypeId, bool isAdmin)
        {
            var sp = new StoredProc("[sp.StationType.Get]", typeof(StationTypeSelectListModel));
            var p = new SqlParameter[2];
            p[0] = new SqlParameter("@StationTypeId", stationTypeId);
            p[1] = new SqlParameter("@IsAdmin", isAdmin);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<StationTypeSelectListModel>().ToList();
            return data;
        }
        public void StationTypeUpdate(ref StationTypeSaveInputModel model)
        {
            _ppnStoredProcs.ExecSp(_stationTypeSaveInputModel, model);
        }
        public StationListDisplayModelPagination GetAllStationDetail(StationParamModel model)
        {
            var sp = new StoredProc<StationParamModel>(typeof(StationListDisplayModel), typeof(Pagination)).HasName("[sp.StationList.Get]");
            var rl = _ppnStoredProcs.ExecSp(sp, model);
            var paginationList = rl.ToList<Pagination>();
            Pagination paginationItm = null;
            if (paginationList.Count > 0) { paginationItm = paginationList[0]; }
            var result = new StationListDisplayModelPagination
            {
                Stations = rl.ToList<StationListDisplayModel>(),
                Pagination = paginationItm
            };
            return result;
        }
        public void StationUpdate(ref StationSaveInputModel model)
        {
            _ppnStoredProcs.ExecSp(_stationSaveInputModel, model);
        }
        public StationDetailDisplayModel GetStationDetail(Int64 stationId)
        {
            var sp = new StoredProc("[sp.StationDetail.Get]", typeof(StationDetailDisplayModel));
            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@StationId", stationId);
            var rl = _ppnStoredProcs.ExecSp(sp, p);
            var data = rl.ToList<StationDetailDisplayModel>().FirstOrDefault();
            return data;
        }
        public List<StationTypeSelectListModel> GetStationTypeSelectList(object byId, string searchBy)
        {
            List<StationTypeSelectListModel> data = null;
            ResultsList rl = null;
            StoredProc sp = null;
            var p = new SqlParameter[1];

            if (!string.IsNullOrEmpty(searchBy) && searchBy.Equals("Location")) {
                p[0] = new SqlParameter("@LocationId", (Int64)byId);
                sp = new StoredProc("[sp.GetStationTypeByLocationId]", typeof(StationTypeSelectListModel));
                rl = _ppnStoredProcs.ExecSp(sp, p);
                data = rl.ToList<StationTypeSelectListModel>().ToList();
            }
            return data;
        }
    }
}
