(function (module) {
	module.controller('SurveyReportSliderViewByParentCtrl', ['$scope', 'API', 'localStorageService', function ($scope, API, localStorageService) {

		var isMobNTab = window.global.isTabOrMobile;

		if (isMobNTab) {
			$scope.isMobNTab = true;
		}
		else {
			$scope.isMobNTab = false;
		}
		$scope.dafaultImg = baseURL + '/Content/assets/images/ppn/user.jpg';
		$scope._surveyUserList = [];
		$scope._selectedUser = {};
		$scope._surveyAnswers = {};
		$scope._selectedEvent = {};

		$scope._userType = "";
		if (localStorage._UserType) {
			$scope._userType = localStorage._UserType;
		}
		var _selectedChildUserId = 0;
		var _isParent = false;
		if ($scope._userType === "Parent") {
			_isParent = true;
			_selectedChildUserId = localStorageService.getSelectdChildUserId();
		}

		var getSurveyForm = function (eventMetaId, surveyId) {
			surveyUrl = eventMetaId ? ('/Survey/GetUserSurveyQuestion/' + eventMetaId + '/' + surveyId + '/' + _selectedChildUserId) : ('/Survey/GetSurveyQuestion/' + surveyId)
			API.get(surveyUrl).then(function (data) {
				if (data && data.Data) {
					// console.log(JSON.stringify(data.Data));
					$scope._surveyAnswers = data.Data.SurveyQuestionJson.SurveyPages[0].SurveyQuestion;
				}
			});
		};


		$scope.$on('ViewSurveyReportParent', function (event, data) {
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
			getSurveyForm(data.EventMetaId, data.SurveyId);
			global.slideModalShow('#surveyReportViewByParentSlider', '.page-header', 'S', { "z-index": "10080" });
		});

		$scope._viewQuestions = function (evt) {
			$scope.$broadcast('OpenSurveyForm',
				{
					SurveyId: evt.SurveyId,
					EventMetaId: evt.EventMetaId,
					EventTitle: evt.EventTitle,
					IsReadOnly: true
				});
		};

		$scope.surveyReportViewByParentSliderCompExp = function () {
			global.slideModalMinMax('#surveyReportViewByParentSlider', '.page-header', 'S', { "z-index": "10080" });
		};

		$scope.surveyReportViewByParentSliderCloseBtn = function () {
			global.slideModalShow('#surveyReportViewByParentSlider', '.page-header', 'S');
			$('#surveyReportViewByParentSlider.popupSlide').removeAttr('size');
			$scope._surveyUserList = [];
			$scope._selectedUser = {};
			$scope._surveyAnswers = {};
		};
		global.sliderResize();


	}]);

})(angular.module('SurveyModule'));