(function (module) {

	module.controller('MessageSliderForCoachCtrl', ['$scope', 'API', '$location', 'blockUI', '$timeout', 'CommonLookupService',
		function ($scope, API, $location, blockUI, $timeout, CommonLookupService) {

			var fullName = "";
			var userIdString = "";

			$scope.$on("OpenMessageSliderFromPublicProfile", function (evt, user) {
				$scope.recipientListPush = [];
				var userIdString = user.UserId + ":I";
				$scope.resetNewMsg();

				$scope._newMsg.Recipients.push(userIdString);
				$scope.recipientListPush.push({ Id: userIdString, Value: user.Name });
				$scope.orginalRecipientNameList.push({ Id: userIdString, Value: user.Name });

				global.slideModalShow('#msgCoachSlider', '.page-header', 'M');
			});


			$scope.$on("OpenMessageSliderForCoach", function (evt, userList) {
				$scope.recipientListPush = [];
				$scope.resetNewMsg();
				var idString = "", name = "";

				for (var i = 0; i < userList.length; i++) {

					idString = userList[i].Id;
					name = userList[i].Name;

					$scope._newMsg.Recipients.push(idString);
					$scope.recipientListPush.push({ Id: idString, Value: name });
					$scope.orginalRecipientNameList.push({ Id: idString, Value: name });
				}

				global.slideModalShow('#msgCoachSlider', '.page-header', 'M');
			});

			$scope.msgCoachSliderCloseBtn = function () {
				global.slideModalShow('#msgCoachSlider', '.page-header', 'M');
			};

			$scope.msgCoachSliderCompExp = function () {
				global.slideModalMinMax('#msgCoachSlider', '.page-header', 'M');
			};

			// Same as MessageCtrl
			var userType = localStorage['_UserType'];
			var _orgId = 0, _sportsID = 0, _seasonId = 0;
			if (localStorage._OrgId) {
				_orgId = localStorage._OrgId;
			}
			if (userType === 'Coach') {
				if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
					_sportsID = localStorage._OrgSportsId;
				}
			}
			if (localStorage._OrgSeasonId) {
				_seasonId = localStorage._OrgSeasonId;
			}

			$scope._newMsg = {};
			$scope._showDetailFlag = false;
			$scope.tempMsgState = '';
			$scope.adhocVisible = false;
			$scope.myFullName = localStorage._FirstName + " " + localStorage._LastName;

			//Signature setting
			$scope.setting = {};
			$scope.useSignature = false;

			$scope.filterByContractStatus = false;

			var checkSignatureSetting = function (type) {
				var defSnippetHtml = '<p></p><p></p><div>--------</div>';
				if (type === 'F') {
					var fwdTemplate = '<br/><br/><br/>----------Forwarded message----------------<br/>' +
						'From: ' + $scope._msgDetail.AuthorName + '<br/>' +
						'Date: ' + moment($scope._msgDetail.SentOnUtc).format('dddd, MMMM Do YYYY, h:mm:ss a') + '<br/>' +
						'Subject: ' + $scope._msgDetail.Subject + '<br/>' +
						'To: ' + $scope.myFullName;

					fwdTemplate += '<br/><br/>';

					if ($scope.useSignature) {
						$scope._replyMsg.Text = fwdTemplate + $scope._msgDetail.Message + defSnippetHtml + $scope.setting.Signature;
					}
					else {
						$scope._replyMsg.Text = fwdTemplate + $scope._msgDetail.Message;
					}
				}
				else if (type === 'R') {
					if ($scope.useSignature) {
						$scope._replyMsg.Text = defSnippetHtml + $scope.setting.Signature;
					}
					else {
						$scope._replyMsg.Text = '';
						// $scope.$apply();
					}
				}
				else {
					if ($scope.useSignature) {
						$scope._newMsg.Text = defSnippetHtml + $scope.setting.Signature;
					}
					else {
						$scope._newMsg.Text = '';
						// $scope.$apply();
					}
				}
			};



			$scope.resetNewMsg = function () {
				$scope._newMsg = {
					Recipients: [],
					Subject: '',
					Text: '',
					MessageState: 'N',
					ParentId: '',
					PrivateMessageGuid: '',
					OrganizationId: _orgId
				};
			};

			$scope._sendMessage = function (type) {
				$scope._newMsg.Recipients = [];
				angular.forEach($scope.recipientListPush, function (item, key) {
					$scope._newMsg.Recipients.push(item.Id);
				});

				if (type === 'draft') {
					$scope._newMsg.MessageState = 'D';
				}

				if (type === 'mail') {
					$scope._newMsg.SendMessageAndMail = true;
					if ($scope._newMsg.Recipients.length < 1) {
						alert('Please choose a recipient.');
						return;
					}
				}
				$scope._newMsg.OrganizationId = _orgId;
				API.post('/Message/SendMessage', JSON.stringify($scope._newMsg), { DefaultSuccessMessage: "Message sent successfully." }).then(function (data) {
					uncheckAllRecipient();
					$scope.resetNewMsg();
					global.slideModalShow('#msgCoachSlider', '.page-header', 'M');
				});
			};

			$scope.contractStatusByName = '';

			//Ad-hoc for coach
			if (userType === 'Coach') {
				$scope.adhocVisible = true;
				$scope.contractStatusList = [];
				$scope.adhocPlayerList = [];
				$scope.contractStatusId = 0;

				$scope.selectedAdhocUserIds = [];
				var oldSelectedAdhocUserIds = [];

				$scope.gradYearLookup = CommonLookupService.gradYearLookupForMessage();

				var getContractStatusList = function () {
					API.get('/Scheduler/GetContractStatus/evaluation').then(function (data) {
						$scope.contractStatusList = data;
						$scope.contractStatusId = global.getMatchedPropertyByProperty($scope.contractStatusList, 'Value', 'Offer', 'Id');
						// $scope.getAdhocPlayerList($scope.contractStatusId);
					});
				};

				$scope.getAdhocPlayerList = function (contractStatusId) {

					$scope.contractStatusId = contractStatusId;
				};

				getContractStatusList();

				$scope.openAdhocModal = function () {
					oldSelectedAdhocUserIds = $scope.selectedAdhocUserIds;
					var idx = -1;
					angular.forEach($scope.adhocPlayerList, function (obj, key) {
						idx = $.inArray(obj.UserId + ":I", $scope._newMsg.Recipients);

						if (idx > -1) {
							$('#chkAdhocPlayer_' + key).prop('checked', true);
						}
						else {
							$('#chkAdhocPlayer_' + key).prop('checked', false);
						}
					});

					//$('#filterByContractStatusChkbox').prop('checked', true);
					$('#adHocModal').modal('show');
				};

				$scope._handleContractStatusCheck = function (userId, index) {
					if (userId === 'all') {
						if ($('#chkContractStatusAll').is(":checked")) {
							$scope.selectedAdhocUserIds = [];
							for (var i = 0; i < $scope.adhocPlayerList.length; i++) {
								$('#chkAdhocPlayer_' + i).prop('checked', $('#chkContractStatusAll').is(":checked"));
								$scope.selectedAdhocUserIds.push($scope.adhocPlayerList[i].UserId);
							}
						}
						else {
							for (var i = 0; i < $scope.adhocPlayerList.length; i++) {
								$('#chkAdhocPlayer_' + i).prop('checked', $('#chkContractStatusAll').is(":checked"));
								$scope.selectedAdhocUserIds = [];
							}
						}
					}
					else {
						if ($('#chkAdhocPlayer_' + index).is(":checked")) {
							$scope.selectedAdhocUserIds.push(userId);
						}
						else {
							$scope.selectedAdhocUserIds.splice($.inArray(userId, $scope.selectedAdhocUserIds), 1);
						}
					}
				};

				var resetAdhocCheckboxes = function () {
					$('#chkContractStatusAll').prop("checked", false);
					$scope._handleContractStatusCheck('all', -1);
					$scope.selectedAdhocUserIds = [];
				};

				$scope.includeAdhocPlayers = function () {
					if (!$scope.filterByContractStatus) {
						$('#adHocModal').modal('hide');
						return;
					};

					var idx = -1;
					angular.forEach($scope.adhocPlayerList, function (obj, key) {
						idx = $.inArray(obj.UserId + ":I", $scope._newMsg.Recipients);
						console.log('idx ' + idx);
						if ($('#chkAdhocPlayer_' + key).is(":checked")) {
							if (idx < 0) {
								$scope._newMsg.Recipients.push(obj.UserId + ":I");
							}
						}
						else if (idx > -1) {
							$scope._newMsg.Recipients.splice(idx, 1);
						}
					});

					$('#adHocModal').modal('hide');
				}

				$scope.excludeAdhocPlayers = function () {
					$scope.selectedAdhocUserIds = oldSelectedAdhocUserIds;
					$('#adHocModal').modal('hide');
				};

				$('#adHocModal').on('hiden.bs.modal', function () {
					var scope = angular.element($("#messageContent")).scope();
					scope.excludeAdhocPlayers();
					scope.$apply();
				});
			}


			//function divExpand(id) {
			//    var id = id;
			//    if ($(id).find('.added-invities-section').height() > 170) {
			//        $(id).find('.added-invities-section-toggle').css({ 'display': 'block' });
			//        $(id).find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
			//    }
			//    else {
			//        $(id).find('.added-invities-section-toggle').css({ 'display': 'none' });
			//        $(id).find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
			//    }
			//    $(id).find('.added-invities-section-toggle').on('click', function () {
			//        var addedInvitiesSectionHeight = $(id).find('.added-invities-section').height();
			//        if ($(this).find('i.fa').hasClass('fa-chevron-circle-down')) {
			//            $(id).find('.added-invities-wrapper').css({ 'height': addedInvitiesSectionHeight + 15 });
			//            $(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-down').addClass('fa-chevron-circle-up');
			//        }
			//        else {
			//            $(id).find('.added-invities-wrapper').css({ 'height': 170 });
			//            $(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-up').addClass('fa-chevron-circle-down');
			//        }
			//    });
			//    console.log(id);

			//};
			//$(document).on('click', '#recipientInMessageCloseBtn , #recipientInMessage .save-edit', function () {
			//    $('#secondpopup .added-invities-section-toggle').unbind('click');
			//});
			//$(document).on('click', 'body', function () {
			//    if ($('#firstpopup, #secondpopup').find('.added-invities-section').height() > 170) {
			//        $('#firstpopup, #secondpopup').find('.added-invities-section-toggle').css({ 'display': 'block' });
			//        $('#firstpopup, #secondpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
			//    }
			//    else {
			//        $('#firstpopup, #secondpopup').find('.added-invities-section-toggle').css({ 'display': 'none' });
			//        $('#firstpopup, #secondpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
			//    }
			//});



			////add Recipient List by Template
			var clearFunction = function () {
				$scope.recipientFilter = {
					Name: '',
					Type: '',
					GradYears: [],
					AgeGroupIds: [],
					CurrentSeasonOnly: true,
					DobStart: '',
					DobEnd: '',
					contractStatusByName: ''
				};
				$('#graduationYearId').val('');
				$('#playerAndTeamNameId').val('');
				$('#chk_pAll').prop('checked', false);
				$('#chk_pAll').removeAttr('checked');
			};
			clearFunction();

			$scope.recipientListPush = [];
			$scope.recipientList = [];
			$scope.orginalRecipientNameList = [];
			var recipientCount = 0;
			var isSaveRecipient = false;
			$scope.isDateOfBirth = false;

			$scope.searchByContractStatus = function () {
				try {
					$("#recipientTemplateGrid").data("kendoGrid").dataSource.read();
				} catch (e) {

					console.log(e);
				}

			};

			$scope.getfilterByContractStatusModl = function (filterByContractStatus) {

				if (filterByContractStatus) {
					$scope.filterByContractStatus = filterByContractStatus;
					try {

						$("#recipientTemplateGrid").data("kendoGrid").dataSource.read();
					}
					catch (e) {

						console.log(e);
					}

				} else {
					$scope.filterByContractStatus = filterByContractStatus;
					try {
						$("#recipientTemplateGrid").data("kendoGrid").dataSource.read();
					} catch (e) {
						console.log(e);
					}
				}

			};

			$scope.setInitialStat = function () {
				uncheckAllRecipient();
			};
			$scope.isOpenRecipientSlider = false;

			$scope.OpenAddRecipientSlider = function () {
				global.slideModalShow('#recipientInMessage', '.page-header', 'M');
				$scope.searchByContractStatus();
				setTimeout(function () {
					divExpand('#secondpopup');
					//console.log(1212);
				}, 1000);
			};

			$scope.selectAllRecipient = function () {

				var len = $scope.recipientList.length;

				if ($('#chk_pAll').prop('checked') == true) {
					for (var i = 0; i < len; i++) {
						if (!global.getMatchedCountByProperty($scope.recipientListPush, 'Id', $scope.recipientList[i].Id)) {
							$scope.recipientListPush.push({ Id: $scope.recipientList[i].Id, Value: $scope.recipientList[i].FullName, index: $scope.recipientList[i].Id.split(":").join('') });
							$('#recipient' + $scope.recipientList[i].Id.split(":").join('')).prop('checked', true);
						}
					}
				}
				else {
					for (var i = 0; i < len; i++) {

						angular.forEach($scope.recipientListPush, function (obj, key) {
							angular.forEach($scope.recipientList, function (dObj, key) {
								if (obj.Id === dObj.Id) {
									var index = global.getMatchedIndexByObject($scope.recipientListPush, 'Id', obj.Id)
									if (index >= 0) {
										$scope.recipientListPush.splice(index, 1);
									}
								}

							});
						});

						$('#recipient' + $scope.recipientList[i].Id.split(":").join('')).prop('checked', false);
						$('#recipient' + $scope.recipientList[i].Id.split(":").join('')).removeAttr('checked');
						//$scope.invitessListPush = [];
					}
				}
			};

			var uncheckAllRecipient = function () {

				angular.forEach($scope.recipientListPush, function (item, key) {

					$('#recipient' + item.Id.split(":").join('')).removeAttr('checked');

				});

				$scope.recipientListPush = [];
				$scope.orginalRecipientNameList = [];
			};

			$scope.checkboxChecked = function (item, isTrue) {

				var checkBoxid = item.Id.split(":").join('');

				if (isTrue) {
					$scope.recipientListPush.push({ Id: item.Id, Value: item.FullName, index: checkBoxid });
				}
				else {
					var index = global.getMatchedIndexByObject($scope.recipientListPush, 'Id', item.Id)
					if (index >= 0) {
						$scope.recipientListPush.splice(index, 1);
					}
				}
			};
			$scope.IsRemoveItem = false;
			$scope.removeRecipient = function (item) {
				$scope.recipientIdList = [];
				var index = global.getMatchedIndexByObject($scope.recipientListPush, 'Id', item.Id)
				if (index >= 0) {
					$scope.recipientListPush.splice(index, 1);
					$('#recipient' + item.index).prop('checked', false);
				}
				angular.forEach($scope.recipientListPush, function (obj, key) {
					$scope.recipientIdList.push(obj.Id)
				});

				$scope.IsRemoveItem = false;
			};

			$scope.saveAllRecipient = function () {
				//add Invitees data in orginal invitees list here//     
				$scope.recipientIdList = [];
				angular.forEach($scope.recipientListPush, function (obj, key) {
					$scope.recipientIdList.push(obj.Id)
				});
				angular.copy($scope.recipientListPush, $scope.orginalRecipientNameList);
				var configs = {
					'z-index': '10080'
				};
				setTimeout(function () {
					global.slideModalShow('#recipientInMessage', '.page-header', 'M', configs);
				}, 500);
			};

			$scope.recipientInMessageCloseBtn = function () {

				try {
					$scope.recipientListPush = [];
					angular.copy($scope.orginalRecipientNameList, $scope.recipientListPush);
					var configs = {
						'z-index': '10080'
					};

					angular.forEach($scope.recipientList, function (item, key) {
						$('#recipient' + item.Id.split(":").join('')).removeAttr('checked');
					});
					global.slideModalShow('#recipientInMessage', '.page-header', 'M', configs);
				}
				catch (e) {
					global.slideModalShow('#recipientInMessage', '.page-header', 'M', configs);
				}

			};

			var getAgeGroup = function () {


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
					//e.success(data['AGEGROUP']);
					$scope.ageLevelList = ageGroupList;
					$scope.AgeGroupId = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : '';
					//$scope.inviteesAgeGroup = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : '';
					//$scope.inviteeFilter.AgeGroupIds = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : []; // temporarily disabled
				});

			}; getAgeGroup();

			$scope.searchByRecipientName = function (isDateOfBirth) {
				$scope.isDateOfBirth = isDateOfBirth;
				$("#recipientTemplateGrid").data("kendoGrid").dataSource.read();
			};


			function composeTabClick(apply) {
				$scope.resetNewMsg();
				checkSignatureSetting();
				$scope.tempMsgState = '';
			};

			$scope.$watch(
				function ($scope) {
					return $scope.selectedAdhocUserIds.length;
				},
				function (newValue) {
					if (newValue !== $scope.adhocPlayerList.length) {
						$('#chkContractStatusAll').prop('checked', false);
					}
					else if ($scope.adhocPlayerList.length !== 0) {
						$('#chkContractStatusAll').prop('checked', true);
					}
				}
			);

			//Signature section
			var resetSignatureSetting = function () {
				$scope.useSignature = false;
				$scope.setting = {
					UseSignature: false,
					Signature: '',
					OrganizationId: _orgId
				};
			};
			resetSignatureSetting();

			var getSignatureSetting = function () {
				API.get('/Message/GetMessageSignature/' + _orgId).then(function (data) {
					if (data.Data) {
						$scope.setting = data.Data;
						$scope.useSignature = $scope.setting.UseSignature;
					}
					else {
						resetSignatureSetting();
					}
				});
			};
			getSignatureSetting();

			$scope.openSignatureModal = function () {
				getSignatureSetting();
				global.slideModalShow('#signatureSlider', '.page-header', 'M');
			};

			$scope._saveSignatureSetting = function () {
				API.post('/Message/SaveMessageSignature', JSON.stringify($scope.setting)).then(function (data) {
					$scope.useSignature = $scope.setting.UseSignature;
					global.slideModalShow('#signatureSlider', '.page-header', 'M');
				});
			};

			$scope.recipientInMessageCompExp = function () {
				global.slideModalMinMax('#recipientInMessage', '.page-header', 'M');
			};

			//$("#signatureSliderCloseBtn").click(function (e) {
			//    global.slideModalShow('#signatureSlider', '.page-header', 'S');
			//});

			//$('#signatureSliderCompExp').click(function () {
			//    global.slideModalMinMax('#signatureSlider', '.page-header', 'S');
			//});

			global.sliderResize();

		}]);

})(angular.module('AdminCoachModuleSPA'));