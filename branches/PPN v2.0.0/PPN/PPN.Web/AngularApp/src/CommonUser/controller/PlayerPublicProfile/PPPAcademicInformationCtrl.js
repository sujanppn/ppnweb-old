(function (module) {
	module.controller('PPPAcademicInformationCtrl', ['$scope', 'API', 'blockUI', '$timeout', '$window', '$location', function ($scope, API, blockUI, $timeout, $window, $location) {


		var _orgId = 0;
		if (localStorage._OrgId > 0 && localStorage._OrgId != undefined) {
			_orgId = localStorage._OrgId;
		}
		$scope.requestedUserId = '';

		$scope.AcaDemicInfo = {
			AcademicInfoId: '0',
			InstitutionName: '',
			Major: '',
			InstitutionType: '',
			CompletedYear: null,
			Counselor: '',
			CounselorPhoneNumber: '',
			CounselorEmail: null,
			GPA: '',
			SATScore: '',
			ACTScore: '',
			Starr: '',
			ClassRank: '',
			Acheivement: '',
			ExtraActivity: '',
			Volunteer: '',
			VisibilityMode: '',
			PhoneNumber: '',
			Address1: '',
			Address2: '',
			City: '',
			CountryId: '',
			StateId: '',
			ZipCode: '',
			UserId: '',
			OrgId: _orgId,
		};

		$scope.sucess = '';
		var GetCountryList = function () {

			API.get("/Values/GetCountry", false).then(function (data) {

				$scope.GetCountryList = data;
				$scope.AcaDemicInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
				$scope.CountrySelectedIndexChange();
			});

		}

		var getvisibilityMode = function (isInit) {
			API.get("/Values/GetVisibilityModes").then(function (data) {
				$scope.GetVisibilityModeList = data;
				if (isInit) { $scope.AcaDemicInfo.VisibilityMode = ($scope.GetVisibilityModeList.length > 0) ? $scope.GetVisibilityModeList[0].Id : ''; }
			});
		};

		//sGet State By Country ID
		$scope.CountrySelectedIndexChange = function () {

			API.get("/Values/GetState/" + $scope.AcaDemicInfo.CountryId).then(function (data) {
				$scope.StateListByCountryID = (data);
				$scope.AcaDemicInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
			});
		}

		var _CleanForm = function () {
			$scope.modelErrors = [];
			$scope.AcaDemicInfo = {};
			$scope.TitleName = "Add Academic Information ";
			$scope.AcaDemicInfo.AcademicInfoId = '0';
			$scope.AcaDemicInfo.CompletedYear = null,
				$scope.AcaDemicInfo.VisibilityMode = '1';
			$scope.AcaDemicInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
			$scope.AcaDemicInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
		};

		var GetAcademicInfoList = function () {

			$scope.requestedUserId = '';
			$scope.requestedUserId = $scope.$parent.currentPlayerId;
			var OrgIdUserIdModel = {
				OrgId: _orgId,
				UserId: $scope.requestedUserId
			};

			API.getWithParams("/Profile/GetAcademicInfo", OrgIdUserIdModel).then(function (data) {
				if (data && data['Data']) {
					$scope.AcademicInfoList = data['Data'];
				}

			});
		}

		$scope.close = function () {
			_CleanForm();

		}

		$scope.AddAcademicInfo = function () {

			_CleanForm();
			getvisibilityMode(true);
			$scope.TitleName = "Add Academic Information";
			global.slideModalShow('#AcademicInformationSlider', '.page-header', 'M');

			$('#AcademicInformationSlider').appendTo($('#AcademicInfoAppendId'));

		}

		$scope.AcademicInformationSliderCloseBtn = function () {

			global.slideModalShow('#AcademicInformationSlider', '.page-header', 'M');
			$('#AcademicInformation.popupSlide').removeAttr('size');
		};

		$scope.AcademicInformationSliderCompExp = function () {

			global.slideModalMinMax('#AcademicInformationSlider', '.page-header', 'M');
		};

		$scope.SummitAademicInformation = function () {

			var isModelValid = true;
			if (isModelValid) {
				$scope.AcaDemicInfo.UserId = $scope.requestedUserId;
				$scope.AcaDemicInfo.OrgId = _orgId;
				API.post("/Profile/SaveAcademicInfo", JSON.stringify($scope.AcaDemicInfo)).then(function (data) {
					$("#add-academics").modal('hide');
					GetAcademicInfoList();
					global.slideModalShow('#AcademicInformationSlider', '.page-header');
					$('#AcademicInformation.popupSlide').removeAttr('size');

				});
			}

		};

		$scope.updateAcademicInfro = function (ObjAcademicInfo) {
			$scope.modelErrors = [];
			$scope.TitleName = "Edit Academic Information ";
			getvisibilityMode(false);
			angular.copy(ObjAcademicInfo, $scope.AcaDemicInfo);
			$(".error-msg").hide();
			//   $("#add-academics").modal('show');
			global.slideModalShow('#AcademicInformationSlider', '.page-header', 'M');
			$('#AcademicInformationSlider').appendTo($('#AcademicInfoAppendId'));
		};

		$scope.deleteAcademicInfo = function (AcademicInfoId) {

			if (confirm('Do you want to delete?')) {
				API.delete('/Profile/DelAcademicInfo/' + AcademicInfoId).then(function (data) {
					GetAcademicInfoList();
				});
			}
		}

		$scope.AcademicInfoInit = function () {
			GetAcademicInfoList();
			GetCountryList();
		};

		$scope.$on('callPPPAcademicInformationCtrlFun', function (event, data) {
			$scope.AcademicInfoInit();
		});

	}]);
})(angular.module('PlayerPublicProfileModule'));