(function (module) {
	module.controller('SurveyReportCtrl', ['$scope', 'API', function ($scope, API) {

		var isMobNTab = window.global.isTabOrMobile;

		if (isMobNTab) {
			$scope.isMobNTab = true;
		}
		else {
			$scope.isMobNTab = false;
		}


		document.title = 'Survey Report';
		var _orgId = 0;
		if (localStorage._OrgId && localStorage._OrgId !== '0') {
			_orgId = parseInt(localStorage._OrgId);
		}
		var _seasonId = 0;
		if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
			_seasonId = parseInt(localStorage._OrgSeasonId);
		}

		$scope._search = {
			EventTitle: ''
		};

		$scope._surveyUserList = [];
		$scope._selectedUser = {};
		$scope._surveyAnswers = {};
		$scope._selectedEvent = {};

		$scope.surveyEventGridOptions = {
			dataSource: {
				schema: {
					data: function (data) {
						return data["EventMetaWithSurveyModel"];
					},
					total: function (data) {
						return data["Pagination"].TotalRecords || 0;
					}
				},
				transport: {
					read: function (e) {
						var dir = "";
						var field = "";
						if (e.data.sort != undefined && e.data.sort[0] != undefined) {
							field = e.data.sort[0].field;
							dir = e.data.sort[0].dir;
						}
						var requestData = {
							PageNumber: e.data.page,
							PageSize: e.data.pageSize,
							OrganizationId: _orgId,
							Direction: dir,
							Field: field,
							SeasonId: _seasonId,
							TimeZoneIdentifier: global.userTimezoneOffset,
							EventTitle: $scope._search['EventTitle'] || ''
						};
						//console.log(requestData);

						API.getWithParams('/survey/GetEventMetaWithSurvey', requestData, { ShowLoader: true }).then(function (data) {

							if (data.Data !== undefined && data.Data !== null) {
								e.success(data.Data);
							}
						}, function (res) {
							e.success({ EventMetaWithSurveyModel: [], Pagination: { TotalRecords: 0 } });
						});

					}
				},
				pageSize: 20,
				serverPaging: true,
				serverSorting: false
			},
			pageable: {
				pageSize: 20,
				pageSizes: [20, 50, 100],
				refresh: true,
				messages: {
					itemsPerPage: ""
				}
			},
			sortable: true,
			groupable: false,
			columns: [
				{ field: "EventTitle", title: "Event Title", width: "20%" },
				{ field: "SurveyName", title: "Survey Name", width: "15%" },
				{ field: "StartDate", title: "Start Date", width: "15%" },
				{ field: "EndDate", title: "End Date", width: "15%" },
				{ field: "", title: "Actions", width: "20%" }
			],
			rowTemplate: kendo.template($('#surveyEventRowTemplate').html())
		};

		$scope._searchEvents = function () {
			try { $scope.surveyEventGridKendo.dataSource.read(); }
			catch (e) { console.log(e); }
		};

		//Survey report
		$scope._viewSurveyReport = function (event) {
			$scope.$broadcast('ViewSurveyReport', {
				EventMetaId: event.EventMetaId,
				SurveyId: event.SurveyId,
				EventTitle: event.EventTitle,
				SurveyName: event.SurveyName
			});
		}

	}]);

})(angular.module('SurveyModule'));