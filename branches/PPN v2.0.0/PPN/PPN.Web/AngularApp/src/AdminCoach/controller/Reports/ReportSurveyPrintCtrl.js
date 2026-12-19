(function (module) {
	module.controller('ReportSurveyPrintCtrl', ['$scope', 'API', '$compile', '$timeout', 'inform', '$location', function ($scope, API, $compile, $timeout, inform, $location) {
		document.title = 'Survey Report Print';

		$('.ppn-float-notification-duebill').hide();
		$timeout(function () {
			$('.ppn-float-notification-duebill').hide();
		}, 400);

		var isMobNTab = window.global.isTabOrMobile;
		$scope.isMobNTab = false;
		if (isMobNTab) {
			$scope.isMobNTab = true;
		}
		var _orgId = 0;
		if (localStorage._OrgId && localStorage._OrgId !== '0') {
			_orgId = parseInt(localStorage._OrgId);
		}
		var _seasonId = 0;
		if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
			_seasonId = parseInt(localStorage._OrgSeasonId);
		}
		$scope.filter = {
			FromDate: moment().subtract(60, "days").format("MM/DD/YYYY"),
			ToDate: moment().format("MM/DD/YYYY"),
			EventMetaId: 0
		};

		var initReport = true;
		$scope._showReport = false;
		$scope._showEventFilters = false;
		$scope._lookupInviteeList = [];
		$scope._lookupEventList = [];
		$scope._surveyData = [];
		$scope._surveyTotals = {};
		$scope._selectedInvitees = [];
		$scope.noReportFound = false;
		$scope._selectedSurveyName = "";
		$scope._selectedPlayerList = [];
		$scope._selectedEventName = "";

		var handleFilterInviteeStates = function () {
			if (!$scope._selectedInvitees.length) {
				$scope._showReport = false;
				$scope._surveyData = [];
				$scope._surveyTotals = {};
				$scope.noReportFound = true;
			}
			else {
				$scope._showReport = true;
				$scope.noReportFound = false;
			}
		};
		$scope._selectedEventName = '';
		$scope.surveyName = '';
		$scope.surveyId = 0;
		$scope.getSurveyInviteeList = function () {
			var eventMetaId = $scope.filter.EventMetaId;
			if (!eventMetaId || eventMetaId === '0') {
				$scope._lookupInviteeList = [];
				$scope._selectedSurveyName = "";
				return;
			}

			$scope._selectedSurveyName = $scope.surveyName;
			var params = {
				EventMetaId: eventMetaId,
				SurveyId: $scope.surveyId,
				PageSize: 100,
				PageNumber: 1,
				Field: "UserFullName",
				Dir: "asc",
				ShowAll: 1
			};

			API.getWithParams('/Survey/GetSurveyUserList', params).then(function (data) {
				if (data && data.Data) {
					$scope._lookupInviteeList = data.Data.SurveyUserListModel;
					$scope._lookupInviteeList = global.addItemIsCheckedAndReturnList($scope._lookupInviteeList);
					$scope._selectedInvitees = [];
					handleFilterInviteeStates();
					selectAllInviteeInitially();
				}
			});
		};
		var buildHtmlForSurveyFootable = function () {
			var inviteeHtml = "";
			var hideColumnAttr = 'data-hide="phone"';
			if ($scope._selectedInvitees.length > 3) {
				hideColumnAttr = 'data-hide="all"';
			}
			else if ($scope._selectedInvitees.length > 2) {
				hideColumnAttr = 'data-hide="phone, tablet"';
			}
			for (var i = 0; i < $scope._selectedInvitees.length; i++) {
				inviteeHtml += '<th data-sort-ignore="true" ' + hideColumnAttr + '>' + $scope._selectedInvitees[i].UserFullName + '</th>'
			}
			var html =
				'<table class="footable table table-striped table-bordered" data-page-size="200" id="tblSurveyData">' +
				'<thead>' +
				'<tr>' +
				'<th>Questions</th>' +
				inviteeHtml +
				'<th>Totals</th>' +
				'</tr>' +
				'</thead>' +
				'<tbody>' +
				'<tr ng-repeat="d in _surveyData track by $index" footable-load-directive class="qtn-row">' +
				'<td>{{d.Question}}</td>' +
				'<td ng-repeat="a in d.PlayerAnswers track by $index">' +
				'<span>{{a.Answer}}</span>' +
				'<span ng-show="a.BodyParts.length">' +
				'<span ng-repeat="b in a.BodyParts track by $index">' +
				'<span>{{b.BodyPart}}</span>' +
				'<span> ({{b.BodyPainType}} {{b.Severity}})</span>' +
				'</span>' +
				'</span>' +
				'<span ng-show="a.Note"><br/><span>{{a.Note}}</span></span>' +
				'</td>' +
				'<td>{{d.Total}}</td>' +
				'</tr>' +
				'</tbody>' +
				'</table>';
			$("#tblSurveyDataWrapper").html("").append(html);
			$compile($("#tblSurveyDataWrapper").contents())($scope);
			$timeout(function () {
				if (initReport) {
					$("#tblSurveyData").footable();
					initReport = false;
				}
				$("#tblSurveyData").trigger("footable_redraw");

				$('#tblSurveyData').trigger('footable_expand_all');
				window.print();
				$timeout(window.close, 200);
			}, 500);
		};

		var selectAllInviteeInitially = function () {
			var _selectedInvitees = [];
			var invList = $scope._lookupInviteeList;
			// console.log('invList');
			// console.log(JSON.stringify(invList));
			//for (var i = 0; i < invList.length; i++) {
			//    _selectedInvitees.push({
			//        IsChecked: true,
			//        SubmittedDate: invList[i].SubmittedDate,
			//        UserFullName: invList[i].UserFullName,
			//        UserId: invList[i].UserId,
			//        UserProfileImage: invList[i].UserProfileImage,
			//        UserSurveyId: invList[i].UserSurveyId
			//    });
			//    $scope._lookupInviteeList[i].IsChecked = true;
			//}

			for (i = 0; i < $scope._selectedPlayerList.length; i++) {

				for (j = 0; j < invList.length; j++) {

					if ($scope._selectedPlayerList[i] == invList[j].UserId) {
						_selectedInvitees.push({
							IsChecked: true,
							SubmittedDate: invList[j].SubmittedDate,
							UserFullName: invList[j].UserFullName,
							UserId: invList[j].UserId,
							UserProfileImage: invList[j].UserProfileImage,
							UserSurveyId: invList[j].UserSurveyId
						});
						$scope._lookupInviteeList[j].IsChecked = true;
					}
				}

			}
			$scope.getSurveyReportOfInvitees(_selectedInvitees);
		};

		$scope.getSurveyReportOfInvitees = function (_selectedInvitees) {

			var eventMetaId = $scope.filter.EventMetaId;
			$scope._selectedInvitees = _selectedInvitees;
			handleFilterInviteeStates();
			if (!eventMetaId || eventMetaId === '0') {
				return;
			}
			if (!$scope._selectedInvitees.length) {
				return;
			}
			var playerUserIds = [];
			angular.forEach($scope._selectedInvitees, function (obj, k) {
				playerUserIds.push(obj.UserId);
			});
			var params = {
				eventMetaId: eventMetaId,
				playerUserIds: playerUserIds.toString()
			};
			API.getWithParams('/report/GetSurveyReport', params).then(function (data) {
				if (data && data.Data) {

					angular.forEach(data.Data.PlayerReports, function (item, key) {
						var tempList = [];
						angular.forEach(item.PlayerAnswers, function (itempa, key) {
							var indx = global.getMatchedIndexByObject(tempList, 'PlayerId', itempa.PlayerId);

							if (indx === -1) {
								tempList.push(itempa);
							} else {

								tempList[indx].Answer = tempList[indx].Answer + "," + itempa.Answer;
							}
						});
						item.PlayerAnswers = [];
						item.PlayerAnswers = tempList;
					});


					$scope._surveyData = data.Data.PlayerReports;
					$scope._surveyTotals = data.Data.Totals;
					buildHtmlForSurveyFootable();
				}
			});
		};

		$scope._openSurveyReportSlider = function (eventMetaId) {
			$scope.filter.EventMetaId = eventMetaId;

			$scope.getSurveyInviteeList();
			// global.slideModalShow('#surveyPlayerReportSlider', '.page-header', 'L');
		};
		$scope.surveyPlayerReportSliderCloseBtn = function () {
			global.slideModalShow('#surveyPlayerReportSlider', '.page-header', 'L');
			$('#surveyPlayerReportSlider.popupSlide').removeAttr('size');
			$("#tblSurveyDataWrapper").html("");
		};
		$scope.surveyPlayerReportSliderCompExp = function () {
			global.slideModalMinMax('#surveyPlayerReportSlider', '.page-header');
		};
		$scope.printSurveyReport = function () {
			$('#tblSurveyData').trigger('footable_expand_all');
			$timeout(function () {
				window.print();
			}, 500);
		};

		var path = $location.search();
		if (path && path.evid) {
			$scope.surveyName = path.sname;
			$scope.surveyId = path.surveyid;
			$scope._openSurveyReportSlider(path.evid);
			$scope._selectedPlayerList = path.splayers.split(',');
			$scope._selectedEventName = path.sen;
		}

	}]);

})(angular.module('AdminCoachModuleSPA'));