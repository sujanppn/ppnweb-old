using System;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using Moq;
using Repository.Pattern.UnitOfWork;
using PPN.API.Controllers;
using PPN.API.Models;
using System.Collections.Generic;
using PPN.Service.User;
using PPN.Service;
using PPN.Entities.Models.User;
using PPN.API.ViewModelService.Setting;

namespace PPN.API.Tests.Controllers
{
    [TestClass]
    public class SettingsControllerTest
    {
        private Mock<IUnitOfWorkAsync> unitOfWorkAsyncMock;
        private Mock<IUserQuestionService> _userQuestionServiceMock;
        private Mock<IUserQuestionAnsService> _userQuestionAnsServiceMock;
        private Mock<IUserProfileService> _userProfileServiceMock;
        private Mock<IVerifyTokenService> _verifyTokenServiceMock;

        private Mock<ISettingViewModelService> _settingViewModelService;


        SettingsController settingsController;
        List<SecurityAnswersModel> userQuestionsMock;

        [TestInitialize]
        public void Initialize()
        {
            
            unitOfWorkAsyncMock = new Mock<IUnitOfWorkAsync>();
            settingsController = new SettingsController(unitOfWorkAsyncMock.Object, _userQuestionServiceMock.Object, _userQuestionAnsServiceMock.Object,
                    _userProfileServiceMock.Object, _verifyTokenServiceMock.Object, _settingViewModelService.Object);

        }

        [TestMethod]
        public void TestMethod1()
        {
        }
    }
}
