using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.StoredProcedures.Models;
using PPN.Entities.StoredProcedures.Models.Org;

namespace PPN.Service.User
{
    public interface IPlayerSettingsService
    {
        PlayerBioSettingsModel GetPlayerBioSettings(int userId, int sportsId, ref string msgType, ref string msgText);
        void SavePlayerBioSettings(int userId, string bioSettingsXml, DateTime? updatedDate, ref string msgType, ref string msgText);
        void GetPlayerStatistics(ref string lookupJson,int orgId, int sportsId, int userId);
        bool SavePlayerStatistics(List<PlayerStatTypes_Update> modelList);
        IEnumerable<MySelectModel> GetAllowedOrganizations(int userId);
        
    }
    public class PlayerSettingsService: IPlayerSettingsService
    {
        private readonly PPNContextSp _ppnStoredProcs;

        public PlayerSettingsService()
        {
            _ppnStoredProcs = new PPNContextSp();
        }

        private readonly StoredProc sp_GetPlayerBioSettings = new StoredProc("[sp.PlayerBioSettings.Get]", typeof(PlayerBioSettingsEntModel), typeof(BioMeasurementMapDBModel));
        private readonly StoredProc<PlayerBioSettingsEntModel_Update> sp_SavePlayerBioSettings = new StoredProc<PlayerBioSettingsEntModel_Update>().HasName("[sp.PlayerBioSettings.Update]");
        private readonly StoredProc sp_GetPlayerStatistics = new StoredProc("[sp.PlayerStatType.Get]");
        private readonly StoredProc<PlayerStatTypes_Update> sp_SavePlayerStatistics = new StoredProc<PlayerStatTypes_Update>().HasName("[sp.PlayerStatType.Update]");
        public PlayerBioSettingsModel GetPlayerBioSettings(int userId, int sportsId, ref string msgType, ref string msgText)
        {
            SqlParameter[] p = new SqlParameter[4];
            p[0] = new SqlParameter("@SportsId", sportsId);
            p[1] = new SqlParameter("@UserId", userId);
            p[2] = new SqlParameter("@MsgType", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            p[3] = new SqlParameter("@MsgText", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };
            var rl = _ppnStoredProcs.ExecSp(sp_GetPlayerBioSettings, p);
            msgType = p[2].Value.ToString();
            msgText = p[3].Value.ToString();
            if (msgType != "OK")
            {
                 return new PlayerBioSettingsModel();
            }

            PlayerBioSettingsModel result = new PlayerBioSettingsModel
            {
                PlayerBioSettings = rl.ToList<PlayerBioSettingsEntModel>(),
                BioMeasurementModel = new List<BioMeasurementModel>()
            };  
            var bioMeasurementDBModel = rl.ToList<BioMeasurementMapDBModel>();

            var distinctCategories = bioMeasurementDBModel.Select(x => x.BioCategoryId).Distinct().ToList();

            foreach (var category in distinctCategories)
            {
                BioMeasurementModel model = new BioMeasurementModel();
                model.BioCategoryId = category;
                model.MeasurementUnits = bioMeasurementDBModel.Where(x => x.BioCategoryId == category).Select(x => new MySelectModel { Id = x.MeasurementUnitId, Value = x.ShortName }).ToList();
                result.BioMeasurementModel.Add(model);
            }

            return result; 
        }

        public void SavePlayerBioSettings(int userId, string bioSettingsXml, DateTime? updatedDate, ref string msgType, ref string msgText)
        {
            var paramObj = new PlayerBioSettingsEntModel_Update
            {
                                PlayerBioSettingXml = bioSettingsXml,
                                //UpdatedDate = updatedDate ?? DateTime.UtcNow,
                                UserId = userId
                            };
            var rl = _ppnStoredProcs.ExecSp(sp_SavePlayerBioSettings, paramObj);
            msgType = paramObj.MsgType;
            msgText = paramObj.MsgText;
        }

        public void GetPlayerStatistics(ref string lookupJson, int orgId, int sportsId, int userId)
        {
            var p = new SqlParameter[4];
            p[0] = new SqlParameter("@OrganizationId", orgId);
            p[1] = new SqlParameter("@SportsId", sportsId);
            p[2] = new SqlParameter("@UserId", userId);
            p[3] = new SqlParameter("@LookupJSON", SqlDbType.VarChar, 8000)
            {
                Direction = ParameterDirection.Output
            };

            _ppnStoredProcs.ExecSp(sp_GetPlayerStatistics, p);
            lookupJson = p[3].Value.ToString();
        }

        public bool SavePlayerStatistics(List<PlayerStatTypes_Update> modelList)
        {
            bool dbUpdateSuccess = true;
            //_ppnStoredProcs.Database.CurrentTransaction.UnderlyingTransaction.Connection.
            //_ppnStoredProcs.Database.BeginTransaction();
            foreach (var model in modelList)
            {
                _ppnStoredProcs.ExecSp(sp_SavePlayerStatistics, model);
                if (model.MsgType != "OK")
                {
                    //_ppnStoredProcs.Database.CurrentTransaction.Rollback();
                    dbUpdateSuccess = false;
                    break;
                }
            }
            if (dbUpdateSuccess)
            {
                //_ppnStoredProcs.Database.CurrentTransaction.Commit();
            }
            return dbUpdateSuccess;
        }

        public IEnumerable<MySelectModel> GetAllowedOrganizations(int userId)
        {
            StoredProc sp_GetMyOrganizations = new StoredProc("[sp.MyAllowedOrganizations.Get]", typeof(MySelectModel));

            var p = new SqlParameter[1];
            p[0] = new SqlParameter("@UserId", userId);

            var rl = _ppnStoredProcs.ExecSp(sp_GetMyOrganizations, p);

            return rl.ToList<MySelectModel>();
        }

    }
}
