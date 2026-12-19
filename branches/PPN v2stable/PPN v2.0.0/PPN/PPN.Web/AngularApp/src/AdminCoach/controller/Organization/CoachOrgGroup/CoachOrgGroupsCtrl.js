

(function (module) {
	module.controller('CoachOrgGroupsCtrl', ['$scope', 'API', '$window', '$timeout', '$filter', function ($scope, API, $window, $timeout, $filter) {

		$window.document.title = "Groups";

		var _userId = 0;
		if (localStorage['_UserId'] && localStorage['_UserId'] !== '0') {
			_userId = localStorage['_UserId'];
		}
		var _orgId = 0;
		if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
			_orgId = localStorage['_OrgId'];
		}
		var _sportsID = 0;
		if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
			_sportsID = localStorage._OrgSportsId;
		}

		var _seasonID = 0;
		if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
			_seasonID = localStorage._OrgSeasonId;
		}

		$scope._organizationName = '';
		$scope._cityName = '';

		var roleList = JSON.parse(localStorage._Roles).ROLELIST;
		var currentOrg = angular.copy(global.getMatchedPropertyByProperty(roleList, 'OrganizationId', _orgId, null));

		if (currentOrg) {
			$scope._organizationName = currentOrg.OrganizationName;
			$scope._cityName = currentOrg.City;
		}

		$scope._orgLogo = '';
		if (localStorage._UserType == 'Coach') {
			$scope._orgLogo = apiBaseURL + localStorage._OrgLogo;
		}


		$scope.SeasonObj = {
			_isCurrentSeasonJoin: true
		};


		$scope.isCoach = localStorage._UserType == "Coach" ? true : false;

		$scope.orgGroupMemberListInView = [];
		$scope.membersListPush = [];
		$scope.membersList = [];
		$scope.membersIdList = [];
		$scope.orginalMembersNameList = [];
		var _clearScopeValue = function () {
			$scope.membersListPush = [];
			$scope.membersList = [];
			$scope.membersIdList = [];
			$scope.orginalMembersNameList = [];
		};
		$scope.orgGroupMemberList = [];
		$scope._group = {};
		$scope._search = {};
		$scope.Heading = '';
		$scope.groupName = '';
		$scope.isCreateMember = false;
		$scope.gradYearLookup = [];
		$scope.ageLevelList = [];
		$scope.positionList = [];
		$scope.defaultUserImage = profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";

		$scope.isFromMemberViewSlider = false;

		$scope._joinGroupUrl = '';
		$scope._fromDateNotWork = '';
		$scope._currentGroupName = '';
		$scope._currentGroupId = '';

		$scope._urlRenew = {
			URLActiveTo: null
		};
		$scope.SeasonObj._isCurrentSeasonJoin = true;
		var currentUrlModl = null;



		$scope.listOfFields = [
			{
				Name: '_isImage',
				DName: 'Image',
				Value: false,
				DpOrder: 1
			},
			{
				Name: '_isFName',
				DName: 'Player Name',
				Value: false,
				DpOrder: 2
			},
			{
				Name: '_isEmail',
				DName: 'Email',
				Value: false,
				DpOrder: 3
			},
			{
				Name: '_isPhone',
				DName: 'Phone',
				Value: false,
				DpOrder: 4
			},
			{
				Name: '_isGender',
				DName: 'Gender',
				Value: false,
				DpOrder: 5
			},
			{
				Name: '_isDob',
				DName: 'DOB',
				Value: false,
				DpOrder: 6
			},
			{
				Name: '_isGraduation',
				DName: 'Graduation',
				Value: false,
				DpOrder: 7
			},
			{
				Name: '_isStatus',
				DName: 'Status',
				Value: false,
				DpOrder: 8
			}
			//{
			//    Name: '_isNotes',
			//    DName: 'Notes',
			//    Value: false,
			//    DpOrder: 8
			//}
		];

		var col = [];
		var setCols = function () {
			col = [
				{
					Name: "#",
					DName: "#",
					DpOrder: 0
				}
			];
		}; setCols();
		$scope.CheckboxModel = {
			_isActive: true,
			_isInactive: true,
			_isTerminated: false,
			_is30DaysTrial: true
		};

		$scope._callPlayerList = function (val) {
			setCols();
			for (var i = 0; i < $scope.listOfFields.length; i++) {
				$scope.listOfFields[i].Value = true;
				var m = {};
				m.Name = $scope.listOfFields[i].Name;
				m.DName = $scope.listOfFields[i].DName;
				m.DpOrder = $scope.listOfFields[i].DpOrder;
				col.push(m);
			}
			if (val == 'print') {
				$scope._isPrintAndExportHideShow = true;
			} else {
				$scope._isPrintAndExportHideShow = false;
			}

			global.slideModalShow('#GroupMembersSelectSlider', '.page-header', 'S');
		};


		$scope.getGroupMemberList = function () {
			$scope._listOfPlayersData = [];
			$scope.orgGroupMemberFilter = [];
			$scope.filterOptions = {
				OrgGroupId: $scope.orgGroupId,
				ShowAll: 1
			};
			API.getWithParams('/organization/GetOrgGroupMember', $scope.filterOptions, true).then(function (data) {
				if (data.Data) {
					$scope.orgGroupMemberFilter = data.Data.GroupMember;
					$scope._listOfPlayersData = data.Data.GroupMember;
				}
			});
		};

		$scope.printAndExportTable = function (value) {
			$scope.getAllPlayers(value);
		};


		$scope.getAllPlayers = function (value) {
			var data = global.getMatchedPropertyByProperty($scope.listOfFields, 'Value', true, null);
			if (data) {
				createTableHeader();
				if (value == 'export') {
					fnExcelReport();
				} else {
					PrintDiv();
				}
			} else {
				alert('Please select fields.');
			}
		};

		$scope.createTable = function (item) {
			if (item.Value) {
				var m = {};
				m.Name = item.Name;
				m.DName = item.DName;
				m.DpOrder = item.DpOrder;
				col.push(m);
			} else {
				for (var i = 0; i < col.length; i++) {
					if (col[i].Name == item.Name) {
						col.splice(i, 1);
					}
				}
			}
			col.sort(function (a, b) {
				return parseFloat(a.DpOrder) - parseFloat(b.DpOrder);
			});

			if (col.length > 1) {
				createTableHeader();
			}
		};

		$scope.SelectedPlayersIds = [];

		$scope.getCurrentMemberOfGroup = function (item) {
			if ($('#chk_pG' + item.UserId).prop('checked')) {
				$scope.SelectedPlayersIds.push({ Id: item.UserId });
			} else {
				var index = global.getMatchedIndexByObject($scope.SelectedPlayersIds, 'Id', item.UserId);
				$scope.SelectedPlayersIds.splice(index, 1);
			}
		};

		$scope.selectAllGroupPlayers = function (orgGroupMemberListInView) {
			var len = orgGroupMemberListInView.length;
			if ($('#chk_ppGroupAll').prop('checked')) {
				for (var i = 0; i < len; i++) {
					if (orgGroupMemberListInView[i].UserStatusName !== 'Released') {
						$('#chk_pG' + orgGroupMemberListInView[i].UserId).prop('checked', true);
						$scope.SelectedPlayersIds.push({ Id: orgGroupMemberListInView[i].UserId });
					}
				}
			}
			else {
				for (var i = 0; i < len; i++) {
					$('#chk_pG' + orgGroupMemberListInView[i].UserId).prop('checked', false);
					$('#chk_pG' + orgGroupMemberListInView[i].UserId).removeAttr('checked');
				}
			}
		};


		var createTableHeader = function () {
			$scope._listOfPlayersDataPush = [];
			var divContainer = document.getElementById("showData");
			divContainer.innerHTML = "";

			// CREATE DYNAMIC TABLE.
			var table = document.createElement("table");
			table.setAttribute("id", "printExportTable");

			//Create HTML Table heaer row Using the col array heaer
			var tr = table.insertRow(-1);                   // TABLE ROW.
			for (var i = 0; i < col.length; i++) {
				var th = document.createElement("th");      // TABLE HEADER.
				th.innerHTML = col[i].DName;
				tr.appendChild(th);
			}
			var len = $scope._listOfPlayersData.length;
			if ($scope.SelectedPlayersIds.length > 0) {
				for (var i = 0; i < len; i++) {
					if (global.getMatchedCountByProperty($scope.SelectedPlayersIds, 'Id', $scope._listOfPlayersData[i].UserId)) {
						$scope._listOfPlayersDataPush.push($scope._listOfPlayersData[i]);
					}
				}
			} else {
				$scope._listOfPlayersDataPush = $scope._listOfPlayersData;
			}

			var myFuncCalls = 0;
			// ADD JSON DATA TO THE TABLE AS ROWS.
			var renderData = function (item, status) {
				myFuncCalls++;
				if (item.UserStatusLookUpName == status) {
					tr = table.insertRow(-1);
					for (var j = 0; j < col.length; j++) {
						var tabCell = tr.insertCell(-1);

						if (col[j].Name == '#') {
							tabCell.innerHTML = "<span>" + myFuncCalls + "</span>";
						}

						if (col[j].Name == '_isImage') {
							item.UserProfileImage = item.UserProfileImage ? item.UserProfileImage : $scope.defaultUserImage;
							tabCell.innerHTML = "<span>" + '<img src="' + item.UserImage + '" width="45" height="45">' + "</span>";
						}
						if (col[j].Name == '_isFName') {
							tabCell.innerHTML = item.UserName;
						}
						if (col[j].Name == '_isStatus') {
							tabCell.innerHTML = item.UserStatusName;
						}

						if (col[j].Name == '_isGraduation') {
							if (item.GraduationYear > 0) {
								tabCell.innerHTML = item.GraduationYear;
							} else {
								tabCell.innerHTML = null;
							}
						}
						if (col[j].Name == '_isGender') {
							tabCell.innerHTML = item.Gender;
						}
						if (col[j].Name == '_isDob') {
							tabCell.innerHTML = $filter('date')(item.BirthDate, "MM/dd/yyyy", "UTC");
						}
						if (col[j].Name == '_isEmail') {
							tabCell.innerHTML = item.UserEmail;
						}
						if (col[j].Name == '_isPhone') {
							tabCell.innerHTML = item.PhoneNumber;
						}
					}
				}
			};

			for (var i = 0; i < $scope._listOfPlayersDataPush.length; i++) {

				if ($scope.CheckboxModel._isActive) {
					if ($scope._listOfPlayersDataPush[i].UserStatusLookUpName == "activeUserstatus") {
						renderData($scope._listOfPlayersDataPush[i], "activeUserstatus");
					}
				}
				if ($scope.CheckboxModel._isInactive) {
					if ($scope._listOfPlayersDataPush[i].UserStatusLookUpName == "inactiveUserstatus") {
						renderData($scope._listOfPlayersDataPush[i], "inactiveUserstatus");
					}
				}

				if ($scope.CheckboxModel._isTerminated) {
					if ($scope._listOfPlayersDataPush[i].UserStatusLookUpName == "releasedUserstatus") {
						renderData($scope._listOfPlayersDataPush[i], "releasedUserstatus");
					}
				}

				if ($scope.CheckboxModel._is30DaysTrial) {
					if ($scope._listOfPlayersDataPush[i].UserStatusLookUpName == "trial30daysUserstatus") {
						renderData($scope._listOfPlayersDataPush[i], "trial30daysUserstatus");
					}
				}

				if (!$scope.CheckboxModel._isTerminated && !$scope.CheckboxModel._isActive && !$scope.CheckboxModel._isInactive && !$scope.CheckboxModel._is30DaysTrial) {
					renderData($scope._listOfPlayersDataPush[i], $scope._listOfPlayersDataPush[i].UserStatusLookUpName);
				}
			}

			// FINALLY ADD THE NEWLY CREATED TABLE WITH JSON DATA TO A CONTAINER.
			divContainer.appendChild(table);
		};

		function PrintDiv() {
			var divToPrint = document.getElementById('printSectionPlayers');
			var popupWin = window.open('', '_blank');
			popupWin.document.open();
			popupWin.document.write('<html> <head><style>table{font-family: Roboto, "Helvetica Neue", Helvetica, Arial, sans-serif;}table, th, td {border: 1px solid #e3e3e3;border-collapse: collapse;color: #4a4a4a;}th, td {padding: 5px;}th {text-align: left;} .activity-log-footer {position: absolute;bottom: 0; width: 100%;visibility:hidden;}table tr:nth-child(even){background:#f7f7f7;}</style></head><body onload="window.print()"> ' + divToPrint.innerHTML + '   </html>');
			popupWin.document.close();
		}

		function fnExcelReport() {

			var tab_text = '<table class="table table-striped" border="1px" style="font-size:15px" ">';
			var textRange;
			var j = 0;
			var tab = document.getElementById('printExportTable'); // id of table
			var copyTab = tab;
			var lines = copyTab.rows.length;
			// the first headline of the table
			if (lines > 0) {
				tab_text = tab_text + '<tr bgcolor="#DFDFDF">' + tab.rows[0].innerHTML + '</tr>';
			}
			// table data lines, loop starting from 1
			for (j = 1; j < lines; j++) {
				tab_text = tab_text + "<tr>" + tab.rows[j].innerHTML + "</tr>";
			}
			tab_text = tab_text + "</table>";
			tab_text = tab_text.replace(/<A[^>]*>|<\/A>/g, "");             //remove if u want links in your table
			tab_text = tab_text.replace(/<img[^>]*>/gi, "");                 // remove if u want images in your table
			tab_text = tab_text.replace(/<input[^>]*>|<\/input>/gi, "");    // reomves input params

			var ua = window.navigator.userAgent;
			var msie = ua.indexOf("MSIE ");

			// if Internet Explorer
			if (msie > 0 || !!navigator.userAgent.match(/Trident.*rv\:11\./)) {
				txtArea1.document.open("txt/html", "replace");
				txtArea1.document.write(tab_text);
				txtArea1.document.close();
				txtArea1.focus();
				sa = txtArea1.document.execCommand("SaveAs", true, "DataTableExport.xls");
			}
			else // other browser not tested on IE 11{
				var uri = 'data:application/vnd.ms-excel,' + encodeURIComponent(tab_text);
			var downloadLink = document.createElement("a");
			downloadLink.href = uri;
			downloadLink.download = $scope.OrgGroupName + ".xls";

			document.body.appendChild(downloadLink);
			downloadLink.click();
			document.body.removeChild(downloadLink);

			//sa = window.open('data:application/vnd.ms-excel,' + encodeURIComponent(tab_text));
			//return (sa);
		};

		$scope.groupsGridOptions = {
			dataSource: {
				schema: {
					data: function (data) {
						return data["Groups"] || [];

					},
					total: function (data) {
						return data["Pagination"].TotalRecords || 0;
					}
				},
				transport: {
					read: function (e) {

						var dir = "asc";
						var field = "";
						if (e.data.sort != undefined && e.data.sort[0] != undefined) {
							field = e.data.sort[0].field;
							dir = e.data.sort[0].dir;
						}

						var isSearchText = ($scope._search.GroupName && $scope._search.GroupName != 'undefined' && typeof $scope._search.GroupName != "undefined") ? true : false;

						$scope.filterOptions = {
							OrganizationId: _orgId,
							PageNumber: (isSearchText) ? 1 : e.data.page,
							PageSize: e.data.pageSize,
							Dir: dir,
							Field: field,
							showAll: '',
							searchText: $scope._search.GroupName
						};

						API.getWithParams('/organization/GetOrgGroup', $scope.filterOptions, true).then(function (data) {

							if (data !== undefined && data !== null) {
								e.success(data["Data"]);
							}
							else {
								e.success({ "Pagination": { TotalRecords: 0 }, "Groups": [] });
							}

						}, function (err) {
							console.log(err);
							e.success({ "Pagination": { TotalRecords: 0 }, "Groups": [] });
						});
					}
				},
				pageSize: 25,
				serverPaging: true,
				serverSorting: true
			},
			rowTemplate: kendo.template($("#rptPLRankingBiometricRowTemplate").html()),
			sortable: true,
			pageable: {
				pageSize: 25,
				pageSizes: [25, 50, 75, 100],
				refresh: true,
				messages: {
					itemsPerPage: ""
				}
			},
			columns: [
				{
					title: "Name",
					field: "Name",
					width: 300

				}, {
					title: "Short Name",
					field: "ShortName",
					width: 100

				},
				{
					title: "Total Members",
					width: 80
				},
				{
					title: "URL",
					width: 50
				},
				{
					title: "Action",
					width: 160
				}
			]
		};

		$scope.reloadGroupsGridOptionsGrid = function () {
			try { $scope.groupsGridOptionsGrid.dataSource.read(); } catch (ex) { }
		};

		$scope._createGroups = function () {

			_clearScopeValue();
			$scope._group = {};

			$scope.Heading = 'Create Group';
			$scope.isCreateMember = true;
			$scope._search = {};
			try {
				$("#gmemberTemplateGrid").data("kendoGrid").dataSource.page(parseInt(1));
			} catch (e) {
				console.log(e);
			}
			global.slideModalShow('#AddEditCoachOrgGroupsSlider', '.page-header', 'M');
		};


		$scope._editGroupMembers = function (item) {
			var membersList = [];
			$scope.membersListPush = [];
			$scope.membersIdList = [];
			$scope.filterOptions = {
				OrgGroupId: item.OrgGroupId,
				ShowAll: 1
			};
			API.getWithParams('/organization/GetOrgGroupMember', $scope.filterOptions, true).then(function (data) {
				if (data.Data) {
					if (data.Data && data.Data.GroupMember.length > 0) {

						angular.forEach(data.Data.GroupMember, function (itm, index) {
							membersList.push({ UserId: itm.UserId, Name: itm.UserName });
						});
						$scope.memberssIdList = [];
						angular.copy(membersList, $scope.membersListPush);
						$scope.orginalMembersNameList = membersList;
						if (membersList) {
							for (var i = 0; i < membersList.length; i++) {
								$scope.membersIdList.push(membersList[i].UserId);
							}
						}
					} else {
						console.log('no members');
					}
					$scope._group.OrgGroupId = item.OrgGroupId;
					$scope._group.GroupName = item.Name;
					$scope._group.GroupSortName = item.ShortName;
					$scope._group.URLActiveTo = item.URLActiveTo;
					$scope.orgPlayerCoachSearch();
					$scope.Heading = 'Update Group';
					global.slideModalShow('#AddEditCoachOrgGroupsSlider', '.page-header', 'M');
				}
			});
		};

		var fromMemberViewSliderModel = {};
		var addMemberFromMemberViewSlider = function (item) {

			$scope.isFromMemberViewSlider = true;
			$scope._editGroupMembers(item);

			fromMemberViewSliderModel = {};
			fromMemberViewSliderModel = item;
		};

		var OpenGroupMemberListRead = function () {
			if ($scope.isFromMemberViewSlider) {
				$scope.$broadcast("OpenGroupMemberListRead", { OrgGroupId: fromMemberViewSliderModel.OrgGroupId, OrgGroupName: fromMemberViewSliderModel.Name, ShortName: fromMemberViewSliderModel.ShortName });
			}
		};

		$scope._deleteGroups = function (item) {
			if (confirm('Are you sure want to delete?')) {
				API.delete('/organization/DeleteOrgGroup/' + item.OrgGroupId + '/' + _orgId).then(function (data) {
					$scope.reloadGroupsGridOptionsGrid();
				});
			}
		};

		$scope.AddEditCoachOrgGroupsSliderCloseBtn = function () {
			global.slideModalShow('#AddEditCoachOrgGroupsSlider', '.page-header', 'M');
			$('#AddEditCoachOrgGroupsSlider.popupSlide').attr('size', '');
		};

		$scope.GroupMembersSelectSliderCompExp = function () {
			global.slideModalMinMax('#GroupMembersSelectSlider', '.page-header', 'M');

		};

		$scope.GroupMembersSelectSliderCloseBtn = function () {
			global.slideModalShow('#GroupMembersSelectSlider', '.page-header', 'M');
			$('#GroupMembersSelectSlider.popupSlide').attr('size', '');
		}

		$scope.AddEditCoachOrgGroupsSliderCompExp = function () {
			global.slideModalMinMax('#AddEditCoachOrgGroupsSlider', '.page-header', 'M');
		};
		$scope._memberSelectSlider = function () {
			$scope._search = {};
			$scope.orgPlayerCoachSearch();
			global.slideModalShow('#GroupMemberSelectSlider', '.page-header', 'L');
		};
		$scope.GroupMemberSelectSliderCloseBtn = function () {
			global.slideModalShow('#GroupMemberSelectSlider', '.page-header', 'L');
			$('#GroupMemberSelectSlider.popupSlide').attr('size', '');
			$scope.closeMembersSlider();
		};
		$scope.GroupMemberSelectSliderCompExp = function () {
			global.slideModalMinMax('#GroupMemberSelectSlider', '.page-header', 'L');
		};


		setTimeout(function () {

			$scope.gmembers_kOptions = {
				dataSource: {
					schema: {
						data: function (data) {
							var checkListCount = 0;
							var dataList = data["TeamAndPlayers"];
							angular.forEach($scope.membersListPush, function (obj, key) {
								angular.forEach(dataList, function (dObj, key) {
									if (obj.UserId == dObj.UserId) {
										dObj.IsChecked = true;
										checkListCount = checkListCount + 1;
									}
								});
							});
							if (dataList.length == checkListCount) {
								$('#chk_pAll').prop('checked', true);
							}
							else {
								$('#chk_pAll').prop('checked', false);
							}
							$scope.membersList = dataList;
							return dataList || [];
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
							var filterOptions = {};
							filterOptions = {
								OrganizationId: _orgId,
								Page: e.data.page,
								PageSize: e.data.pageSize,
								Dir: dir,
								Field: field,
								SeasonId: '',
								BirthDateFrom: '',
								BirthDateTo: '',
								FromCurrentSeasonOnly: false,
								TryoutNonMembers: '',
								SearchText: $scope._search.searchText ? $scope._search.searchText : '',
								Type: $scope._search.Type ? $scope._search.Type : "P,C",
								AgeGroupIdArray: $scope._search.AgeGroupIds ? $scope._search.AgeGroupIds.toString() : '',
								GraduationYearArray: $scope._search.GradYears ? $scope._search.GradYears.toString() : '',
								PositionArray: $scope._search.positionIds ? $scope._search.positionIds.toString() : ''
							};
							API.getWithParams('/Scheduler/GetTeamsAndPlayersV2', filterOptions).then(function (data) {
								$scope.isCreateMember = false;
								if (data["Data"]) {
									e.success(data["Data"]);
								} else {
									e.success({ "Pagination": { TotalRecords: 0 }, "TeamAndPlayers": [] });
								}

							});
						}
					},
					pageSize: 20,
					serverPaging: true,
					serverSorting: true
				},
				rowTemplate: kendo.template($("#gmemberListTemplate").html()),
				sortable: true,
				pageable: {
					pageSize: 20,
					pageSizes: [20, 50, 100, 200],
					refresh: true,
					messages: {
						itemsPerPage: ""
					}
				},
				columns: [{
					headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_pAll' ng-click='selectAllPlayers()' /><label class='k-checkbox-label' for='chk_pAll'></label>",
					width: "5%"
				}, {
					title: "Image",
					width: "9%"
				},
				{
					title: "Name",
					field: "Name",
					width: "50%"
				}, {
					title: "Member Type",
					field: "InviteeType",
					width: "15%"
				}, {
					title: "Date Of Birth",
					field: "BirthDate",
					width: "15%"
				}, {
					title: "Graduation Year",
					field: "GraduationYear",
					width: "15%"
				},
				{
					title: "Position",
					field: "PlayerPosition",
					width: "15%"
				}
				]
			};
		}, 1000);

		function fn_DateCompare(DateA, DateB) {
			var a = new Date(DateA);
			var b = new Date(DateB);
			var msDateA = Date.UTC(a.getFullYear(), a.getMonth() + 1, a.getDate());
			var msDateB = Date.UTC(b.getFullYear(), b.getMonth() + 1, b.getDate());

			if (parseFloat(msDateA) < parseFloat(msDateB))
				return -1;  // lt
			else if (parseFloat(msDateA) == parseFloat(msDateB))
				return 0;  // eq
			else if (parseFloat(msDateA) > parseFloat(msDateB))
				return 1;  // gt
			else
				return null;  // error
		};
		$scope.isMsgHideShow = false;


		$scope._viewURl = function (item) {


			currentUrlModl = item;

			$scope.SeasonObj._isCurrentSeasonJoin = true;
			if (item.URLActiveTo) {
				$scope._urlRenew.URLActiveTo = moment.utc(item.URLActiveTo.toString()).format('MM/DD/YYYY');
			}
			else {
				$scope._urlRenew.URLActiveTo = null;
			}



			var date = moment.utc().format('MM/DD/YYYY');
			$scope.SeasonObj._isCurrentSeasonJoin = true;
			$scope._currentGroupId = item.OrgGroupId;

			if (item.GroupGUID && item.GroupGUID != '0') {
				var url = "";

				if ($scope.SeasonObj._isCurrentSeasonJoin) {
					url = baseURL + '/account/#/joingroup' + '?groupcode=' + item.GroupGUID + '&spId=' + _sportsID + '&cSId=' + _seasonID;
				} else {
					url = baseURL + '/account/#/joingroup' + '?groupcode=' + item.GroupGUID + '&spId=' + _sportsID;
				}

				$scope._joinGroupUrl = url;
				if (item.URLActiveTo) {
					$scope._fromDateNotWork = moment.utc(item.URLActiveTo.toString()).format('MM/DD/YYYY');
					var value = fn_DateCompare($scope._fromDateNotWork, date);
					if (value == -1) {
						$scope.isMsgHideShow = true;
					} else {
						$scope.isMsgHideShow = false;
					}
				}
				$scope._currentGroupName = item.Name;
				global.slideModalShow('#GroupJoinUrlCopySlider', '.page-header', 'M');

				setTimeout(function () {

					$scope.$apply(function () {
						$scope.SeasonObj._isCurrentSeasonJoin = true;
					});

				}, 100);
			} else {
				var model = {};
				model.OrgGroupId = item.OrgGroupId;
				model.OrgId = _orgId;
				if (!item.URLActiveTo) {
					model.RenewDate = true;
				} else {
					model.RenewDate = false;
				}
				API.post('/Organization/OrgGroupGuidUpdate', model, { ShowSuccessMessage: false }).then(function (data) {


					data = data.Data;
					var url = "";

					currentUrlModl.GroupGUID = data.GroupGUID;

					if ($scope.SeasonObj._isCurrentSeasonJoin) {
						url = baseURL + '/account/#/joingroup' + '?groupcode=' + data.GroupGUID + '&spId=' + _sportsID + '&cSId=' + _seasonID;
					} else {
						url = baseURL + '/account/#/joingroup' + '?groupcode=' + data.GroupGUID + '&spId=' + _sportsID;
					}



					$scope._joinGroupUrl = url;
					if (data.URLActiveTo) {
						$scope._fromDateNotWork = moment.utc(data.URLActiveTo.toString()).format('MM/DD/YYYY');
					}
					var value = fn_DateCompare($scope._fromDateNotWork, date);
					var value = fn_DateCompare($scope._fromDateNotWork, date);
					if (value == -1) {
						$scope.isMsgHideShow = true;
					} else {
						$scope.isMsgHideShow = false;
					}
					$scope._currentGroupName = item.Name;
					global.slideModalShow('#GroupJoinUrlCopySlider', '.page-header', 'M');


					setTimeout(function () {

						$scope.$apply(function () {
							$scope.SeasonObj._isCurrentSeasonJoin = true;
						});

					}, 500);
				});
			}
		};



		$scope._setCurrentSeasionOrNot = function (value) {

			if (value) {
				$scope._joinGroupUrl = baseURL + '/account/#/joingroup' + '?groupcode=' + currentUrlModl.GroupGUID + '&spId=' + _sportsID + '&cSId=' + _seasonID;
			} else {
				$scope._joinGroupUrl = baseURL + '/account/#/joingroup' + '?groupcode=' + currentUrlModl.GroupGUID + '&spId=' + _sportsID;
			}
		};

		var currentDate = moment.utc(new Date().toString()).format('MM/DD/YYYY');

		$scope._renewUrlDate = function () {
			var model = {};
			model.OrgGroupId = $scope._currentGroupId;
			model.OrgId = _orgId;
			model.RenewDate = true;
			model.URLActiveTo = $scope._urlRenew.URLActiveTo;

			API.post('/Organization/OrgGroupGuidUpdate', model).then(function (data) {
				data = data.Data;

				$scope._fromDateNotWork = moment.utc(data.URLActiveTo.toString()).format('MM/DD/YYYY');
				var value = fn_DateCompare($scope._fromDateNotWork, currentDate);
				if (value == -1) {
					$scope.isMsgHideShow = true;
				} else {
					$scope.isMsgHideShow = false;
				}
			});
		};

		$scope.GroupJoinUrlCopySliderCloseBtn = function () {
			global.slideModalShow('#GroupJoinUrlCopySlider', '.page-header', 'S');
			$('#GroupJoinUrlCopySlider.popupSlide').attr('size', '');
		};
		$scope.GroupJoinUrlCopySliderCompExp = function () {
			global.slideModalMinMax('#GroupJoinUrlCopySlider', '.page-header', 'S');
		};

		$scope.getGradYearLookup = function () {
			$scope.gradYearLookup = [];
			var currentYear = (new Date()).getFullYear();
			for (var i = currentYear - 5; i < currentYear + 20; i++) {
				$scope.gradYearLookup.push({ Id: i, Value: i });
			}
		};
		$scope.getGradYearLookup();
		$scope.ageLevelList = {
			transport: {
				read: function (e) {
					API.get('/CommonLookup/GetGeneralLookupBySportsId/' + _sportsID + '/AGEGROUP').then(function (data) {
						var length = data["AGEGROUP"].length;
						var objAgeGroup = {};
						var ageGroupList = data["AGEGROUP"];
						for (var i = 0; i < length; i++) {
							if (ageGroupList[i].Value == "All Ages") {
								objAgeGroup = ageGroupList[i];
								ageGroupList.splice(i, 1)
								ageGroupList.unshift(objAgeGroup);
							}
						}
						e.success(ageGroupList);
					});
				}
			}
		};
		var getPositionList = function () {
			API.get("/SportsType/GetSportPositions/" + _sportsID).then(function (data) {
				$scope.positionList = data;
			});
		}; getPositionList();
		$scope.selectAllPlayers = function () {
			var len = $scope.membersList.length;
			if ($('#chk_pAll').prop('checked') == true) {
				for (var i = 0; i < len; i++) {
					if (!global.getMatchedCountByProperty($scope.membersListPush, 'UserId', $scope.membersList[i].UserId)) {
						$scope.membersListPush.push({ UserId: $scope.membersList[i].UserId, Name: $scope.membersList[i].Name, index: $scope.membersList[i].UserId });
						$('#gmember' + $scope.membersList[i].UserId).prop('checked', true);
					}
				}
			}
			else {
				for (var i = 0; i < len; i++) {

					angular.forEach($scope.membersListPush, function (obj, key) {
						angular.forEach($scope.membersList, function (dObj, key) {
							if (obj.UserId === dObj.UserId) {
								var index = global.getMatchedIndexByObject($scope.membersListPush, 'UserId', obj.UserId)
								if (index >= 0) {
									$scope.membersListPush.splice(index, 1);
								}
							}

						});
					});
					$('#gmember' + $scope.membersList[i].UserId).prop('checked', false);
					$('#gmember' + $scope.membersList[i].UserId).removeAttr('checked');
					//$scope.invitessListPush = [];
				}
			}
		};
		$scope.checkboxChecked = function (item, isTrue) {
			var checkBoxid = item.UserId;
			if (isTrue) {
				$scope.membersListPush.push({ UserId: item.UserId, Name: item.Name, index: checkBoxid, });
			}
			else {
				var index = global.getMatchedIndexByObject($scope.membersListPush, 'UserId', item.UserId)
				if (index >= 0) {
					$scope.membersListPush.splice(index, 1);
				}
			}
		};
		$scope.removeMembers = function (item) {
			$scope.membersIdList = [];
			var index = global.getMatchedIndexByObject($scope.membersListPush, 'UserId', item.UserId)
			if (index >= 0) {
				$scope.membersListPush.splice(index, 1);
				$('#gmember' + item.UserId).prop('checked', false);
			}
			angular.forEach($scope.membersListPush, function (obj, key) {
				$scope.membersIdList.push(obj.UserId)
			});
		};
		$scope.saveAllMembers = function () {
			$scope.membersIdList = [];
			angular.forEach($scope.membersListPush, function (obj, key) {
                $scope.membersIdList.push(obj.UserId);
			});
			angular.copy($scope.membersListPush, $scope.orginalMembersNameList);
			global.slideModalShow('#GroupMemberSelectSlider', '.page-header', 'M');
			$('#GroupMemberSelectSlider.popupSlide').attr('size', '');
		};
		$scope._saveGroupMembers = function () {
			var groupMembersList = [];
			if ($scope.membersIdList && $scope.membersIdList.length > 0) {
				angular.forEach($scope.membersIdList, function (item, index) {
					groupMembersList.push(parseInt(item));
				});
			}
			var saveObj = {
				OrgGroupId: ($scope._group.OrgGroupId && $scope._group.OrgGroupId != '0') ? $scope._group.OrgGroupId : 0,
				OrganizationId: _orgId,
				Name: $scope._group.GroupName,
				ShortName: $scope._group.GroupSortName,
				UserIds: groupMembersList,
				URLActiveTo: $scope._group.URLActiveTo
			};
			API.post('/Organization/SaveOrgGroup', saveObj).then(function (data) {
				$scope.reloadGroupsGridOptionsGrid();
				$scope.AddEditCoachOrgGroupsSliderCloseBtn();
				if ($scope.isFromMemberViewSlider) {
					OpenGroupMemberListRead();
				}
			});
		};
		$scope.closeMembersSlider = function () {
			angular.copy($scope.orginalMembersNameList, $scope.membersListPush);
			if ($scope.orginalMembersNameList.length <= 0) {
				$('#chk_pAll').prop('checked', false);
				$scope.selectAllPlayers();
			}
		};
		$scope.orgPlayerCoachSearch = function () {
			try {
				$("#gmemberTemplateGrid").data("kendoGrid").dataSource.read();
			} catch (e) {
				console.log(e);
			}
		};

		$scope._viewGroupMembers = function (item) {
			$scope.SelectedPlayersIds = [];
			$scope.orgGroupId = item.OrgGroupId;
			$scope.OrgGroupName = item.Name;
			$scope.getGroupMemberList();
			$scope.$broadcast("OpenGroupMemberListSlider", { OrgGroupId: item.OrgGroupId, OrgGroupName: item.Name, ShortName: item.ShortName, IsAddOrgMember: true }, addMemberFromMemberViewSlider);
		};


		//Chat Slider
		$scope.orgGroupChat = {};

		var initOrgGroupChat = function () {
			$scope.orgGroupChat = {
				ChatId: "",
				Message: "",
				GroupName: ""
			};
		};

		var createNewChatGroup = function (orgGroupId, groupName) {
			if (!orgGroupId) {
				return;
			}
			var model = {
				ChatId: 0,
				GroupName: groupName,
				OrgGroupIds: orgGroupId ? orgGroupId.toString() : ""
			};
			var config = {
				ShowSuccessMessage: false
			};
			API.post("/Chat/ChatGroupCreate", model, config).then(function (data) {
				if (data.Data) {
					$scope.orgGroupChat.ChatId = data.Data.ChatId;
					$scope.orgGroupChat.GroupName = groupName;
					global.slideModalShow('#orgGroupChatSlider', '.page-header', 'S');
				}
			});
		};

		var getChatDetailByGroupId = function (orgGroupId, groupName) {
			API.get("/Chat/GetChatDetailByGroupId?groupId=" + orgGroupId + "&groupType=G").then(function (data) {
				if (data.Data) {
					$scope.orgGroupChat.ChatId = data.Data.ChatId;
					$scope.orgGroupChat.GroupName = data.Data.GroupName;
					global.slideModalShow('#orgGroupChatSlider', '.page-header', 'S');
				}
				else {
					createNewChatGroup(orgGroupId, groupName);
				}
			});
		};

		$scope.openChatSlider = function (orgGroupId, orgGroupName) {
			initOrgGroupChat();
			//get chatId or create event chat group
			getChatDetailByGroupId(orgGroupId, orgGroupName);
		};

		$scope.sendChatMessage = function () {
			var msg = {
				ChatId: $scope.orgGroupChat.ChatId,
				ChatMemberUserId: 0,
				Message: $scope.orgGroupChat.Message,
				MessageType: "G"
			};
			var config = { DefaultSuccessMessage: "Message sent successfully.", LoaderText: "Sending.." };
			API.post("/Chat/ChatUpdate", msg, config).then(function (data) {
				// update view
				initOrgGroupChat();
				global.slideModalShow('#orgGroupChatSlider', '.page-header', 'S');
			});
		};


		function expandingDiv(id) {
			viewAllFlag = false;
			var id = id;
			$(document).ready(function () {
				if ($(id).find('.added-invities-section').height() > 150) {
					$(id).find('.added-invities-section-toggle').css({ 'display': 'block' });
					viewAllFlag = true;
				}
				else {
					$(id).find('.added-invities-section-toggle').css({ 'display': 'none' });
					viewAllFlag = false;
				}
				$(id).find('.added-invities-section-toggle').on('click', function () {
					var addedInvitiesSectionHeight = $(id).find('.added-invities-section').height();
					if (viewAllFlag) {
						$(id).find('.added-invities-wrapper').css({ 'height': addedInvitiesSectionHeight + 15 });
						$(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-down');
						$(id).find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
						viewAllFlag = false;
					}
					else {
						$(id).find('.added-invities-wrapper').css({ 'height': 150 });
						$(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-up');
						$(id).find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
						viewAllFlag = true;
					}
				});
			});
		}


		// You can still access the clipboard.js event
		$scope.onSuccess = function (e) {
			$('#cid').show();
			setTimeout(function () {
				$('#cid').hide();
			}, 4000);
		};
		$(document).on('click', '#addinvitieslistiner', function () {
			expandingDiv('#secondpopup');
		});
		$(document).on('click', 'body', function () {
			expandingDiv('#firstpopup');
			expandingDiv('#secondpopup');
		});
		global.sliderResize();

	}]);

	//module.controller('GroupMemberListCtrl', ['$scope', 'API', '$window', function ($scope, API, $window) {

	//    $scope.orgGroupMemberListInView = [];
	//    $scope.orgGroupName = "";
	//    //$scope.apiUrl = apiURL;

	//    var getGroupMemberList = function (orgGroupId) {
	//        $scope.filterOptions = {
	//            OrgGroupId: orgGroupId,
	//            ShowAll: 1
	//        };
	//        API.getWithParams('/organization/GetOrgGroupMember', $scope.filterOptions, true).then(function (data) {
	//            if (data.Data) {
	//                $scope.orgGroupMemberListInView = data.Data.GroupMember;
	//            }
	//        });
	//    }

	//    $scope.$on("OpenGroupMemberListSlider", function (event, data) {
	//        if (data) {
	//            $scope.orgGroupName = data.OrgGroupName;
	//            getGroupMemberList(data.OrgGroupId);
	//            global.slideModalShow('#MembersViewSlider', '.page-header', 'S');
	//        }
	//        else {
	//            $scope.orgGroupMemberListInView = [];
	//        }

	//    });

	//}]);

})(angular.module('AdminCoachModuleSPA'));