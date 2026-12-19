(function (module) {
	module.controller('SurveyReportSliderCtrl', ['$scope', 'API', function ($scope, API) {


        try {
            var isMobNTab = window.global.isTabOrMobile;


            if (isMobNTab) {
                $scope.isMobNTab = true;
            }
            else {
                $scope.isMobNTab = false;
            }
        } catch (ex) { return;}
        

		var _orgId = 0;
		if (localStorage._OrgId && localStorage._OrgId !== '0') {
			_orgId = parseInt(localStorage._OrgId);
		}
		var _seasonId = 0;
		if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
			_seasonId = parseInt(localStorage._OrgSeasonId);
		}

		$scope.dafaultImg = baseURL + '/Content/assets/images/ppn/user.jpg';
		$scope._surveyUserList = [];
		$scope._selectedUser = {};
		$scope._surveyAnswers = {};
		$scope._selectedEvent = {};

        
        $scope.getUserListOfSurvey = function (EventMetaId, SurveyId) {
            getSurveyUserList(EventMetaId, SurveyId);
        }

		var getSurveyUserList = function (eventMetaId, surveyId) {
			if (!eventMetaId || eventMetaId === '0') {
				return;
			}
			var params = {
				EventMetaId: eventMetaId,
				SurveyId: surveyId,
				PageSize: 100,
				PageNumber: 1
			};
			API.getWithParams('/Survey/GetSurveyUserList', params).then(function (data) {
				$scope._surveyUserList = [];

				if (data && data.Data) {
					$scope._surveyUserList = data.Data.SurveyUserListModel;
					if ($scope._surveyUserList && $scope._surveyUserList.length > 0) {
						$scope._selectedUser = $scope._surveyUserList[0];

						$scope.getUserSurveyAnswers($scope._selectedUser);
					}
				}
			});
		};

		$scope.getUserSurveyAnswers = function (user) {
			if (!user) {
				return;
			}
			$scope._selectedUser = user;
            API.get('/Survey/GetUserSurveyAnsV2/' + user.UserSurveyId).then(function (data) {
				if (data && data.Data) {
					try {
						$scope._surveyAnswers = data.Data.SurveyPages[0].SurveyQuestion;
                    } catch (e) {
                        console.log(e);
					}
				}
			});
		};

		$scope.$on('ViewSurveyReport', function (event, data) {
			//console.log(data);
			$scope._surveyUserList = [];
			$scope._selectedUser = {};
			$scope._surveyAnswers = {};

			var surveyName = data.SurveyName;
			if (!surveyName) {

				try {
					surveyName = global.getMatchedPropertyByProperty($scope.tempSurveyLookup, 'SurveyId', data.SurveyId, 'SurveyName');
					if (surveyName == null) {
						surveyName = 'Survey Report';
					}
				} catch (e) {
					console.log(e);
				}
			}

			$scope._selectedEvent = {
				EventMetaId: data.EventMetaId,
				SurveyId: data.SurveyId,
				EventTitle: data.EventTitle,
				SurveyName: surveyName
			};



			getSurveyUserList($scope._selectedEvent.EventMetaId, $scope._selectedEvent.SurveyId);
			//global.slideModalShow('#surveyReportSlider', '.page-header', 'M');


			global.slideModalShow('#surveyReportSlider', '.page-header', 'L', { "z-index": "10080" });

		});

		$scope._viewQuestions = function (evt) {
			$scope.$broadcast('OpenSurveyForm',
				{
					SurveyId: evt.SurveyId,
					EventMetaId: evt.EventMetaId,
					EventTitle: evt.EventTitle,
					IsReadOnly: false
				});
		};

		$scope.surveyReportSliderCompExp = function () {
			global.slideModalMinMax('#surveyReportSlider', '.page-header', 'L', { "z-index": "10080" });
		};

		$scope.surveyReportSliderCloseBtn = function () {
			global.slideModalShow('#surveyReportSlider', '.page-header', 'L');
			$('#surveyReportSlider.popupSlide').removeAttr('size');
			$scope._surveyUserList = [];
			$scope._selectedUser = {};
			$scope._surveyAnswers = {};
		};
		global.sliderResize();

	}]);

})(angular.module('SurveyModule'));