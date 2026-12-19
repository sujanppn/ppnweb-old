using System;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using System.Collections.Generic;
using PPN.Entities.StoredProcedures.Models.Scheduler;
using Moq;
using PPN.Entities;
using CodeFirstStoredProcs;
using System.Data.SqlClient;
using PPN.Service.Scheduler;
using PPN.Entities.Models.Scheduler;
using Repository.Pattern.Ef6;
using PPN.Entities.StoredProcedures;
using Repository.Pattern.DataContext;
using Repository.Pattern.Ef6.Factories;

namespace PPN.API.Tests.Services
{
    [TestClass]
    public class TaskServiceTest
    {
        private Mock<Repository<EventModel>> _repositoryMock;
        private Repository<EventModel> realRepo;
        private Mock<UnitOfWork> _unitOfWorkMock;
        private Mock<IRepositoryProvider> _repoProviderMock;
        private int organizationId =2;
        private string searchText = "mySearchWord";
        private int userId = 3;
        private Mock<PPNContext> _ppnContextMock;
        private Mock<IPPNStoredProcedures> storedProcPpn;
        List<TeamAndPlayerModel> teamAndPlayerModelList;

        [TestInitialize]
        public void Initialize()
        {
            teamAndPlayerModelList = new List<TeamAndPlayerModel>();
            teamAndPlayerModelList.Add(new TeamAndPlayerModel() { ID = "1", Name = "Team1", InviteeType = "T" });
            teamAndPlayerModelList.Add(new TeamAndPlayerModel() { ID = "2", Name = "Team2", InviteeType = "T" });
            teamAndPlayerModelList.Add(new TeamAndPlayerModel() { ID = "2", Name = "Player1", InviteeType = "P" });
            teamAndPlayerModelList.Add(new TeamAndPlayerModel() { ID = "3", Name = "Player2", InviteeType = "P" });
            teamAndPlayerModelList.Add(new TeamAndPlayerModel() { ID = "1", Name = "Coach1", InviteeType = "C" });
            teamAndPlayerModelList.Add(new TeamAndPlayerModel() { ID = "5", Name = "Coach2", InviteeType = "C" });

            _repoProviderMock = new Mock<IRepositoryProvider>();
            _ppnContextMock = new Mock<PPNContext>();
            _unitOfWorkMock = new Mock<UnitOfWork>(_ppnContextMock.Object, _repoProviderMock.Object);
            storedProcPpn = new Mock<IPPNStoredProcedures>();
            //realRepo = new Repository<EventModel>(_ppnContextMock.Object, _unitOfWorkMock.Object);
            _repositoryMock = new Mock<Repository<EventModel>>(_ppnContextMock.Object, _unitOfWorkMock.Object);

            var repo2 = realRepo;
        }

        [TestMethod]
        public void GetTeamAndPlayerTest()
        {
         //   //Arrange
         //   var returnData = new ResultsList();
         //   List<object> testData = new List<object>(teamAndPlayerModelList);
         //   returnData.Add(testData);
         //   storedProcPpn.Setup(x => x.ExecSp(It.IsAny<StoredProc>(), It.IsAny<IEnumerable<SqlParameter>>())).Returns(returnData);
         ////   TaskService taskService = new TaskService(_repositoryMock.Object);
            
         //   //Act
         //   var result = taskService.GetTeamAndPlayer(userId, searchText, organizationId);

         //   //Assert
         //   Assert.IsNotNull(result);
         //   Assert.AreEqual(6, result.Count);
         //   Assert.IsInstanceOfType(result[0], typeof(TeamAndPlayerModel));
        }
    }
}
