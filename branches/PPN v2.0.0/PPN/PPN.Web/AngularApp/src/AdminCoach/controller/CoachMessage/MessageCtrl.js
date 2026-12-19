
(function (module) {

	module.controller('MessageCtrl', ['$scope', 'API', 'inform', 'FileService', '$location', 'blockUI', '$timeout', '$window', 'CommonLookupService', 'localStorageService',
		'$rootScope', 'dialogService', '$upload',
		function ($scope, API, inform, FileService, $location, blockUI, $timeout, $window, CommonLookupService, localStorageService, $rootScope, dialogService, $upload) {

			$window.document.title = "Messages";

			var userType = localStorage['_UserType'];
			var _orgId = 0;
			if (localStorage._OrgId) {
				_orgId = localStorage._OrgId;
			}

			var _sportsID = 0;
			if (localStorage._UserType == 'Coach') {
				$scope.isCoach = true;
				if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
					_sportsID = localStorage._OrgSportsId;
				}
			}

			var _seasonId = 0;
			if (localStorage._OrgSeasonId) {
				_seasonId = localStorage._OrgSeasonId;
			}

			$scope._inboxMsg = [];
			$scope._sentMsg = [];
			$scope._draftMsg = [];
			$scope._newMsg = {};
			$scope._msgDetail = {};
			$scope.deleteInboxIds = [];
			$scope.deleteSentIds = [];
			$scope.deleteDraftIds = [];
			$scope._replyMsg = {
				Text: ''
			};
			$scope._msgDraftDetail = {
				AttachedFile: []
			};
			$scope._showDetailFlag = false;
			$scope.tempMsgState = '';
			$scope.pagination = {
				PageNumber: 1,
				PageSize: 10,
				TotalRecords: 0,
				TotalPages: 0
			};
			$scope.tab = 'inbox';
			$scope.draftGuid = "";
			$scope.adhocVisible = false;
			$scope.myFullName = localStorage._FirstName + " " + localStorage._LastName;

			$scope.kendoEditorTools = [
				'formatting',
				'bold',
				'italic',
				'underline',
				'justifyleft',
				'justifyCenter',
				'justifyRight',
				'justifyFull',
				'insertUnorderedList',
				'insertOrderedList',
				'indent',
				'outdent',
				'insertHyperlink',
				'insertImage',
				'createTable',
				'foreColor',
				'backColor',

			];

			if (localStorageService.getMyLicenseType !== 'coachbasic') {
				$scope.kendoEditorTools.push({
					name: 'MessageTemplate',
					//tooltip: 'Message Template',
					//exec: function (e) {
					//    $scope.openMsgSnippetListSlider();
					//},
					template: '<i class="fa fa-file-text-o fs-16 margin-15 snippet-icon" aria-hidden="true" ng-click="openMsgSnippetListSlider()" title="Insert message template"></i>'
				});
			}

			function divExpand(id) {
				var id = id;
				if ($(id).find('.added-invities-section').height() > 170) {
					$(id).find('.added-invities-section-toggle').css({ 'display': 'block' });
					$(id).find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
				}
				else {
					$(id).find('.added-invities-section-toggle').css({ 'display': 'none' });
					$(id).find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
				}
				$(id).find('.added-invities-section-toggle').on('click', function () {
					var addedInvitiesSectionHeight = $(id).find('.added-invities-section').height();
					if ($(this).find('i.fa').hasClass('fa-chevron-circle-down')) {
						$(id).find('.added-invities-wrapper').css({ 'height': addedInvitiesSectionHeight + 15 });
						$(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-down').addClass('fa-chevron-circle-up');
					}
					else {
						$(id).find('.added-invities-wrapper').css({ 'height': 170 });
						$(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-up').addClass('fa-chevron-circle-down');
					}
				});
				//console.log(id);
			};


			//Signature setting
			$scope.setting = {};
			$scope.useSignature = false;
			$scope.guidForDelete = '';

			var resetCheckAllBoxes = function () {
				$scope.deleteInboxIds = [];
				$scope.deleteSentIds = [];
				$scope.deleteDraftIds = [];
				$('input.msg:checkbox').prop('checked', false);
			}

			resetCheckAllBoxes();
			$scope.filterByContractStatus = false;

			$scope.isAddRecipientClicked = false;

			var checkSignatureSetting = function (type) {
				var defSnippetHtml = '<p></p><p></p><div>--------</div>';
				if (type === 'F') {
					var fwdTemplate = '<br/><br/><br/>----------Forwarded message----------------<br/>' +
						'From: ' + $scope._msgDetail.AuthorName + '<br/>' +
						'Date: ' + moment($scope._msgDetail.SentOnUtc).format('dddd, MMMM Do YYYY, h:mm:ss a') + '<br/>' +
						'Subject: ' + $scope._msgDetail.Subject + '<br/>' +
                        'To: ' + $scope.myFullName + '<br/>' + 'Message: ';

					//angular.forEach($scope._msgDetail.InviteesList, function (obj, key) {
					//    if (key > 0) {
					//        fwdTemplate += ', ';
					//    }
					//    fwdTemplate += '<span>' + obj.InviteeName + '</span>';
					//});
					fwdTemplate += '';

					if ($scope.useSignature) {
                        $scope._replyMsg.Text = fwdTemplate + $scope._msgDetail.Message + '<br/>' + defSnippetHtml + $scope.setting.Signature;
					}
					else {
                        $scope._replyMsg.Text = fwdTemplate + $scope._msgDetail.Message + '<br/>';
					}
				}
				else if (type === 'R') {
					var fwdTemplate = '<br/><br/><br/>----------Reply for message----------------<br/>' +
						'From: ' + $scope._msgDetail.AuthorName + '<br/>' +
						'Date: ' + moment($scope._msgDetail.SentOnUtc).format('dddd, MMMM Do YYYY, h:mm:ss a') + '<br/>' +
						'Subject: ' + $scope._msgDetail.Subject + '<br/>' +
                        'To: ' + $scope.myFullName + '<br/>' + 'Message: ';
					fwdTemplate += '';

					if ($scope.useSignature) {
						$scope._replyMsg.Text = fwdTemplate + $scope._msgDetail.Message + '<br/>' + defSnippetHtml + $scope.setting.Signature;
					}
					else {
						$scope._replyMsg.Text = fwdTemplate + $scope._msgDetail.Message + '<br/>';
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

            $scope._inboxCurrentPage = "";
			var getInboxMsg = function () {
				API.get('/Message/GetInbox?PageNumber=' + $scope.pagination['PageNumber'] + "&PageSize=" + $scope.pagination['PageSize'], { ShowLoader: true }).then(function (data) {
					//console.log(data);
					if (data !== undefined && data !== null) {
						$scope._inboxMsg = data['InboxMessageList'];
                        $scope.pagination = data['Pagination'];

                        $scope._inboxCurrentPage = $scope.pagination.PageNumber; 

					}
				});
			};

            $scope._sentmailCurrentPage = "";
			var getSentMsg = function () {
				API.get('/Message/GetSentMessages?PageNumber=' + $scope.pagination['PageNumber'] + "&PageSize=" + $scope.pagination['PageSize']).then(function (data) {
					//console.log(data);
					if (data !== undefined && data !== null) {
						$scope._sentMsg = data['SentMessageList'];
                        $scope.pagination = data['Pagination'];

                        $scope._sentmailCurrentPage = $scope.pagination.PageNumber; 
					}
				});
			};

			var getDraftMsg = function () {
				API.get('/Message/GetDrafts?PageNumber=' + $scope.pagination['PageNumber'] + "&PageSize=" + $scope.pagination['PageSize']).then(function (data) {
					//console.log(data);
					if (data !== undefined && data !== null) {
						$scope._draftMsg = data['SentMessageList'];
						$scope.pagination = data['Pagination'];
					}
				});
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

			$scope._resendMessage = function (type) {

				if (type === 'R') {

					$scope._replyMsg.MessageState = 'R';
					$scope._replyMsg.Recipients = [];

					angular.forEach($scope.recipientListPush, function (item, key) {
						$scope._replyMsg.Recipients.push(item.Id);
					});
				}
				else if (type === 'F') {
					$scope._replyMsg.MessageState = 'F';

					angular.forEach($scope.recipientListPush, function (item, key) {
						$scope._replyMsg.Recipients.push(item.Id);
					});
				}

				$scope._replyMsg.Subject = $scope._msgDetail.Subject;
				$scope._replyMsg.ParentId = $scope._msgDetail.GUID;
				$scope._replyMsg.PrivateMessageGuid = "";//$scope._msgDetail.GUID;

				$scope._replyMsg.OrganizationId = _orgId;
				API.post('/Message/SendMessage', JSON.stringify($scope._replyMsg)).then(function (data) {
					//console.log(data);
					$scope._msgDetail = {};
					$scope._replyMsg = {};
					$scope.recipientListPush = [];
					if ($scope.tab === 'sent') {
						$scope.goBackToMsgList('sent');
					}
					else {
						$scope.goBackToMsgList('inbox');
					}
				});
			};

			$scope._sendMessage = function (type) {
				$scope._newMsg.Recipients = [];
				angular.forEach($scope.recipientListPush, function (item, key) {
					$scope._newMsg.Recipients.push(item.Id);
				});
		
				if (type === 'draft') {
					$scope._newMsg.MessageState = 'D';
					if ($scope._msgDraftDetail && $scope._msgDraftDetail.AttachedFile && $scope._msgDraftDetail.AttachedFile.length > 0) {
						if (($scope.msgFiles.length + $scope._msgDraftDetail.AttachedFile.length) > 5) {
							alert("Maximum upload 5 files");
							return;
						}
					}
				}

				if (type === 'compose') {

					if ($scope._msgDraftDetail && $scope._msgDraftDetail.AttachedFile && $scope._msgDraftDetail.AttachedFile.length > 0) {
						if (($scope.msgFiles.length + $scope._msgDraftDetail.AttachedFile.length) > 5) {
							alert("Maximum upload 5 files");
							return;
						}
					}
				}

				if (type === 'mail') {
					$scope._newMsg.SendMessageAndMail = true;
					if ($scope._newMsg.Recipients.length < 1) {
						alert('Please choose a recipient.');
						return;
					}
					if ($scope._msgDraftDetail && $scope._msgDraftDetail.AttachedFile && $scope._msgDraftDetail.AttachedFile.length > 0) {
						if (($scope.msgFiles.length + $scope._msgDraftDetail.AttachedFile.length) > 5) {
							alert("Maximum upload 5 files");
							return;
						}
					}
				}
				$scope._newMsg.OrganizationId = _orgId;

				var commonBlock = blockUI.instances.get('commonBlockUI');


				//handle file attach
				var msgFileModel = $scope.msgFiles && $scope.msgFiles.length ? $scope.msgFiles : "";
				$scope.msgFileUpload[0] = $upload.upload({
					url: apiURL + "/Message/SendMessageV2",
					method: "POST",
					data: { message: $scope._newMsg },
					file: msgFileModel
				}).success(function (data, status) {
					commonBlock.stop();
					if (type === 'draft') {
						var config = {
							ShowLoader: true,
							LoaderText: "Updating..",
							ShowSuccessMessage: true,
							ShowErrorMessage: true,
							DefaultSuccessMessage: "Draft saved successfully."
						}
					} else {
						var config = {
							ShowLoader: true,
							LoaderText: "Updating..",
							ShowSuccessMessage: true,
							ShowErrorMessage: true,
							DefaultSuccessMessage: "Message sent successfully."
						}
					}
					global.apiSuccessHandler(data, status, "post", inform, config, "");

					uncheckAllRecipient();
					$scope.resetNewMsg();
					$scope._msgDraftDetail = [];
					initMsgFile();
					// global.slideModalShow('#msgCoachSlider', '.page-header', 'M');


				}).error(function (data, status) {
					commonBlock.stop();
					global.apiErrorHandler(data, status, inform);

				});

				//API.post('/Message/SendMessage', JSON.stringify($scope._newMsg), { DefaultSuccessMessage: "Message sent successfully." }).then(function (data) {
				//    uncheckAllRecipient();
				//    $scope.resetNewMsg();
				//    $scope.goBackToMsgList('compose');
				//});
			};

			$scope._getMsgDetail = function (id, tab) {

				$scope.guidForDelete = '';
				$scope.guidForDelete = id;

				API.get('/Message/GetMessageDetails/' + id, { ShowLoader: true }).then(function (data) {
					//console.log(data);
					if (data) {
						$scope._msgDetail = data;
						$scope._showDetailFlag = true;

						if (tab === 'inbox') {
							$scope.tab = 'inbox';
							$(".msg-tabs-wrapper .thisTab").hide();
							$('.msg-tabs-wrapper .current').removeClass('current');
							$('.msg-tabs-wrapper .clickhereInbox').addClass('current');
						}
						var recipientSource = [];
						$scope.recipientListPush = [];
						$scope.orginalRecipientNameList = [];
						if (tab == 'sent') {
							angular.forEach(data['InviteesList'], function (obj, key) {
								var model = {};
								model.Id = obj.InviteeId + ":" + obj.InviteeType;
								model.Value = obj.InviteeName;
								$scope.recipientListPush.push(model);
								$scope.orginalRecipientNameList.push(model);
							});
						}
						if (tab == 'inbox') {
							var model = {}
							//  $scope._replyMsg.Recipients.push($scope._msgDetail.AuthorId + ':I');
							model.Id = $scope._msgDetail.AuthorId + ':I';
							model.Value = $scope._msgDetail.AuthorName;
							$scope.recipientListPush.push(model);
							$scope.orginalRecipientNameList.push(model);
						}
					}
				});

			};

			$scope._getDraftDetail = function (guid) {
				composeTabClick(false);
				API.get('/Message/GetMessageDetails/' + guid, { ShowLoader: true }).then(function (data) {
					if (data) {
						$scope._msgDraftDetail = data;

						$scope._newMsg = {
							Recipients: [],
							Subject: data['Subject'],
							Text: data['Message'],
							MessageState: 'N',
							ParentId: '',
							PrivateMessageGuid: guid
						};

						$scope.draftGuid = guid;
						var recipientSource = [];
						$scope.recipientListPush = [];
						$scope.orginalRecipientNameList = [];

						angular.forEach(data['InviteesList'], function (obj, key) {
							recipientSource.push(obj.InviteeId + ":" + obj.InviteeType);

							var model = {};
							model.Id = obj.InviteeId + ":" + obj.InviteeType;
							model.Value = obj.InviteeName;
							$scope.recipientListPush.push(model);
							$scope.orginalRecipientNameList.push(model);

						});

						//for (var i = 0; i < $scope._msgDraftDetail.AttachedFile.length; i++) {

						//	var model = {};

						//	model.name = $scope._msgDraftDetail.AttachedFile[i].FileName;

						//	$scope.msgFiles.push(model);
						//}

						setTimeout(function () {
							$scope._newMsg.Recipients = recipientSource;
							//$scope.recipientListPuse = [];

							//if ($scope.recipientList && $scope.recipientList.length > 0) {

							//    var lenA = $scope._newMsg.Recipients.length;
							//    var lenB = $scope.recipientList.length;

							//    for (var i = 0; i < lenB; i++) {
							//        for (var j = 0; j < lenA; j++) {
							//            if ($scope._newMsg.Recipients[j] == $scope.recipientList[i].Id) {
							//                $scope.recipientListPush.push($scope.recipientList[i]);
							//                $scope.orginalRecipientNameList.push($scope.recipientList[i]);
							//                break;
							//            }
							//        }
							//    }
							//}

						}, 0);
						// location.href = '#draft#' + guid;
					}
				});
			};

			$scope.removeDraftMsgFile = function (item) {
				var model = {
					Path: item.FilePath,
					Guid: item.FileGuid,
					MessageGUID: $scope._msgDraftDetail.GUID

				}
				API.post('/Message/DeleteAttachedFile', model, { ShowLoader: true }).then(function (data) {
					var index = $scope._msgDraftDetail.AttachedFile.indexOf(item);
					$scope._msgDraftDetail.AttachedFile.splice(index, 1);
				});
			}

			//Amrit
			$scope.downloadPDF = function (files) {
				//console.log(files);
				FileService.download("/Message/GetFile/" + files.FileGuid, files.FileName);
			}
			//

			$scope._deleteInboxMsg = function () {
				if ($scope.deleteInboxIds.length === 0) {
					return;
				}
				if (confirm("Are you sure you want to delete?")) {
					API.post('/Message/DeleteInboxMessage', JSON.stringify({ MessageGuid: $scope.deleteInboxIds })).then(function (data) {
						$scope.deleteInboxIds = [];
						getInboxMsg();
						resetCheckAllBoxes();
					});
				}
			};

			$scope._handleInboxCheck = function (guid, index) {
				if (guid === 'all') {
					if ($('#chkInboxAll').is(":checked")) {
						$scope.deleteInboxIds = [];
						for (var i = 0; i < $scope._inboxMsg.length; i++) {
							$('#chkInbox_' + i).prop('checked', $('#chkInboxAll').is(":checked"));
							$scope.deleteInboxIds.push($scope._inboxMsg[i].GUID);
						}
					}
					else {
						for (var i = 0; i < $scope._inboxMsg.length; i++) {
							$('#chkInbox_' + i).prop('checked', $('#chkInboxAll').is(":checked"));
							$scope.deleteInboxIds = [];
						}
					}
				}
				else {
					if ($('#chkInbox_' + index).is(":checked")) {
						$scope.deleteInboxIds.push(guid);
					}
					else {
						$scope.deleteInboxIds.splice($.inArray(guid, $scope.deleteInboxIds), 1);
					}
				}
			};

			$scope._handleSentMsgCheck = function (guid, index) {
				if (guid === 'all') {
					if ($('#chkSentAll').is(":checked")) {
						$scope.deleteSentIds = [];
						for (var i = 0; i < $scope._sentMsg.length; i++) {
							$('#chkSent_' + i).prop('checked', $('#chkSentAll').is(":checked"));
							$scope.deleteSentIds.push($scope._sentMsg[i].GUID);
						}
					}
					else {
						for (var i = 0; i < $scope._sentMsg.length; i++) {
							$('#chkSent_' + i).prop('checked', $('#chkSentAll').is(":checked"));
							$scope.deleteSentIds = [];
						}
					}
				}
				else {
					if ($('#chkSent_' + index).is(":checked")) {
						$scope.deleteSentIds.push(guid);
					}
					else {
						$scope.deleteSentIds.splice($.inArray(guid, $scope.deleteSentIds), 1);
					}
				}
			};

			$scope._handleDraftMsgCheck = function (guid, index) {
				if (guid === 'all') {
					if ($('#chkDraftAll').is(":checked")) {
						$scope.deleteDraftIds = [];
                        for (var i = 0; i < $scope._draftMsg.length; i++) {
							$('#chkDraft_' + i).prop('checked', $('#chkDraftAll').is(":checked"));
							$scope.deleteDraftIds.push($scope._draftMsg[i].GUID);
						}
					}
					else {
						for (var i = 0; i < $scope._draftMsg.length; i++) {
							$('#chkDraft_' + i).prop('checked', $('#chkDraftAll').is(":checked"));
							$scope.deleteDraftIds = [];
						}
					}
				}
				else {
					if ($('#chkDraft_' + index).is(":checked")) {
						$scope.deleteDraftIds.push(guid);
					}
					else {
						$scope.deleteDraftIds.splice($.inArray(guid, $scope.deleteDraftIds), 1);
					}
				}
			};

			$scope._deletePrivateMsg = function (type) {

				var model = {
					MessageGuid: []
				};
				if (type === 'sent') {
					if ($scope.deleteSentIds.length === 0) {
						return;
					}
					else {
						model.MessageGuid = $scope.deleteSentIds;
					}
				}
				else if (type === 'draft') {
					if ($scope.deleteDraftIds.length === 0) {
						return;
					}
					else {
						model.MessageGuid = $scope.deleteDraftIds;
					}
				}

				if (confirm("Are you sure you want to delete?")) {
					API.post('/Message/DeletePrivateMessage', JSON.stringify(model)).then(function (data) {
						if (type === 'sent') {
							$scope.deleteSentIds = [];
							getSentMsg();
						}
						else if (type === 'draft') {
							$scope.deleteDraftIds = [];
							getDraftMsg();
						}
						resetCheckAllBoxes();
					});
				}
			};

			$scope.goBackToMsgList = function (type) {
				if (type === 'inbox') {
					$(".clickhereInbox").trigger('click');
				}
				else if (type === 'sent') {
					$(".clickhereSentMail").trigger('click');
				}
				else if (type === 'draft') {
					$(".clickhereAllMail").trigger('click');
				}
				else if (type === 'compose') {
					$(".clickhereCompose").trigger('click');
				}
			};

			// length of guid = 36 with 4 hiphens included
			var hashURL = location.hash;

			if (hashURL.length > 1) {
				var tab = hashURL.substring(1, hashURL.lastIndexOf('#'));
				var detailGuid = hashURL.substring(hashURL.lastIndexOf('#') + 1, hashURL.length);
				if (detailGuid.length === 36) {
					if (tab === 'draft') {
						$scope._getDraftDetail(detailGuid);
					}
					else {
						$scope._getMsgDetail(detailGuid, tab);
					}
				}
			}
			else {
				getInboxMsg();
			}

			var initUrl = function () {
				var path = $location.search();
				var detailGuid = path.inbox;
				if (detailGuid) {
					var tabInbox = "inbox";
					$scope._getMsgDetail(path.inbox, tabInbox);
				}
				else {
					getInboxMsg();
				}
			};
			initUrl();

			$scope.onReplyOrFwdClick = function (type) {
				if (type === 'R') {
					$scope.tempMsgState = 'R';
					checkSignatureSetting('R');
				}
				else if (type === 'F') {
					$scope.tempMsgState = 'F';
					$scope._replyMsg.Recipients = [];
					checkSignatureSetting('F');

					setTimeout(function () {
						$('#thirdpopup .added-invities-section-toggle').unbind('click');
						$('#fourthpopup .added-invities-section-toggle').unbind('click');
						divExpand('#thirdpopup');
						divExpand('#fourthpopup');

					}, 1000);

				}

			};

			$scope.nextPage = function () {

				if ($scope.pagination['PageNumber'] < $scope.pagination['TotalPages']) {
					$scope.pagination['PageNumber'] = $scope.pagination['PageNumber'] + 1;
					if ($scope.tab === 'inbox') {
						getInboxMsg();
					}
					else if ($scope.tab === 'sent') {
						getSentMsg();
					}
					else if ($scope.tab === 'draft') {
						getDraftMsg();
					}
				}
			};

			$scope.previousPage = function () {

				if ($scope.pagination['PageNumber'] > 1) {
					$scope.pagination['PageNumber'] = $scope.pagination['PageNumber'] - 1;
					if ($scope.tab === 'inbox') {
						getInboxMsg();
					}
					else if ($scope.tab === 'sent') {
						getSentMsg();
					}
					else if ($scope.tab === 'draft') {
						getDraftMsg();
					}
				}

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

			////add Recipient List by Template
			var clearFunction = function () {
				$scope.recipientFilter = {
					Name: '',
					Type: '',
					GradYears: [],
					AgeGroupIds: [],//($scope.ageLevelList && $scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : [],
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

			setTimeout(function () {

				$scope.recipient_kOptions = {
					dataSource: {
						schema: {
							data: function (data) {

								if (data["TeamAndIndividuals"]) {
									$scope.recipientList = [];
									var checkListCount = 0;
									var dataList = data["TeamAndIndividuals"];
									angular.forEach($scope.recipientListPush, function (obj, key) {
										angular.forEach(dataList, function (dObj, key) {
											if (obj.Id === dObj.Id) {
												dObj.IsChecked = true;
												checkListCount = checkListCount + 1;
											}

										});
									});

									if (dataList.length === checkListCount) {
										$('#chk_pAll').prop('checked', true);
									}
									else {
										$('#chk_pAll').prop('checked', false);
									}
									$scope.recipientList = dataList;
									return data["TeamAndIndividuals"] || [];

								} else {

									if (data["AdhocPlayers"]) {


										$scope.recipientList = [];
										var checkListCount = 0;
										var dataList = data["AdhocPlayers"];
										angular.forEach($scope.recipientListPush, function (obj, key) {
											angular.forEach(dataList, function (dObj, key) {
												if (obj.Id === dObj.Id) {
													dObj.IsChecked = true;
													checkListCount = checkListCount + 1;
												}

											});
										});

										if (dataList.length === checkListCount) {
											$('#chk_pAll').prop('checked', true);
										}
										else {
											$('#chk_pAll').prop('checked', false);
										}
										$scope.recipientList = dataList;
										return data["AdhocPlayers"] || [];
									}
									else {
										return [];
									}
								}

							},
							total: function (data) {
								if (data && data["Pagination"]) {
									return data["Pagination"].TotalRecords || 0;
								} else {

									return 0;
								}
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
								if ($scope.isDateOfBirth) {
									filterOptions = {
										OrgId: _orgId,
										Page: e.data.page,
										PageSize: e.data.pageSize,
										Dir: dir,
										Field: field,
										SeasonId: _seasonId,
										BirthDateFrom: $scope.recipientFilter.DobStart ? $scope.recipientFilter.DobStart : '',
										BirthDateTo: $scope.recipientFilter.DobEnd ? $scope.recipientFilter.DobEnd : '',
										FromCurrentSeasonOnly: $scope.recipientFilter.CurrentSeasonOnly
									};
								}
								else {
									filterOptions = {
										OrgId: _orgId,
										Page: e.data.page,
										PageSize: e.data.pageSize,
										Dir: dir,
										Field: field,
										SeasonId: _seasonId,
										SearchText: $scope.recipientFilter.Name ? $scope.recipientFilter.Name : '',
										AgeGroupIdArray: $scope.recipientFilter.AgeGroupIds ? $scope.recipientFilter.AgeGroupIds.toString() : '',
										GraduationYearArray: $scope.recipientFilter.GradYears ? $scope.recipientFilter.GradYears.toString() : '',
										Type: $scope.recipientFilter.Type ? $scope.recipientFilter.Type : '',
										FromCurrentSeasonOnly: $scope.recipientFilter.CurrentSeasonOnly
										//PositionArray: $scope.recipientFilter.positionIds ? $scope.recipientFilter.positionIds.toString() : ''
									};
								}

								if ($scope.isAddRecipientClicked) {
									if ($scope.filterByContractStatus) {

										var filterOptionsByContractStauts = {
											ContractStatusId: $scope.contractStatusId,
											OrgId: _orgId,
											SearchText: $scope.recipientFilter.contractStatusByName
										};

										API.getWithParams('/Message/GetPlayersByFiltering', filterOptionsByContractStauts).then(function (data) {

											if (data !== undefined && data !== null) {

												angular.forEach(data["Data"].AdhocPlayers, function (item, index) {
													try {
														item.UserId = item.Id.slice(0, item.Id.indexOf(':'));
														item.UserType = "P";
													} catch (e) {
														console.log(e);
													}
												});
												e.success(data["Data"]);
											}
											else {
												e.success({ "Pagination": { TotalRecords: 0 }, "AdhocPlayers": [] });
											} console.log(data);

										}, function (err) {
											console.log(err);
											e.success({ "Pagination": { TotalRecords: 0 }, "AdhocPlayers": [] });
										});

									} else {

										API.getWithParams('/Message/GetTeamAndIndividualWithFilter', filterOptions).then(function (data) {

											if (data !== undefined && data !== null) {

												angular.forEach(data["Data"].TeamAndIndividuals, function (item, index) {
													try {
														item.UserId = item.Id.slice(0, item.Id.indexOf(':'));
													} catch (e) {
														console.log(e);
													}

												});

												e.success(data["Data"]);
											}
											else {
												e.success({ "Pagination": { TotalRecords: 0 }, "TeamAndIndividuals": [] });
											}

										}, function (err) {
											console.log(err);
											e.success({ "Pagination": { TotalRecords: 0 }, "TeamAndIndividuals": [] });
										});
									}
								} else {
									e.success([]);
								}
							}
						},
						pageSize: 50,
						serverPaging: true,
						serverSorting: true
					},
					rowTemplate: kendo.template($("#recipientListTemplate").html()),
					sortable: true,
					pageable: {
						pageSize: 50,
						pageSizes: [20, 50, 100],
						refresh: true,
						messages: {
							itemsPerPage: ""
						}
					},
					columns: [
						{
							headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_pAll' ng-click='selectAllRecipient()'/><label class='k-checkbox-label'for='chk_pAll'></label> ",
							width: "5%"
						},
						{
							title: "Name",
							field: "FullName",
							width: "45%"
						}, {
							title: "Date Of Birth",
							field: "DateOfBirth",
							width: "20%"
						},
						{
							title: "Status",
							field: "StatusName",
							width: "10%"
						},
						{
							title: "Graduation Year",
							field: "GraduationYear",
							width: "15%"
						},
						{
							title: "Type",
							field: "UserType",
							width: "10%"
						}
					],
				};

			}, 500);


			var getPositionList = function () {
				API.get("/SportsType/GetSportPositions/" + _sportsID).then(function (data) {
					$scope.positionList = data;
				});
			}; getPositionList();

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
				$scope.isAddRecipientClicked = true;
				$scope.searchByRecipientName();
				global.slideModalShow('#recipientInMessage', '.page-header', 'M');
				setTimeout(function () {
					divExpand('#secondpopup');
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
					$scope.ageLevelList = ageGroupList;
					$scope.AgeGroupId = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : '';
				});

			}; getAgeGroup();

			$scope.searchByRecipientName = function (isDateOfBirth) {
				$scope.isDateOfBirth = isDateOfBirth;
				$("#recipientTemplateGrid").data("kendoGrid").dataSource.read();
			};

			$scope.getGroupMemberListView = function (item) {
				var orgGroupId = item.UserId;
				$scope.$broadcast("OpenGroupMemberListSlider", { OrgGroupId: orgGroupId, OrgGroupName: item.FullName });
			};

			function composeTabClick(apply) {
				$(".msg-tabs-wrapper .thisTab").hide();
				$(".msg-tabs-wrapper .clickhereComposeBox").show();
				$('.msg-tabs-wrapper .current').removeClass('current');
				$(".msg-tabs-wrapper .clickhereCompose").addClass('current');
				$scope._showDetailFlag = false;
				$scope._msgDraftDetail = {};
				$scope._replyMsg = {};
				$scope.resetNewMsg();
				checkSignatureSetting();
				$scope.tempMsgState = '';
				$scope.tab = 'compose';
				$scope.pagination['PageNumber'] = 1;
				resetCheckAllBoxes();
				if (apply) {
					//  $scope.$apply();
				}
				//fix for snippet icon
				$(".snippet-icon").parent().css("float", "right");
			};

			$(".clickhereCompose").click(function () {
				composeTabClick(true);
			});

            $scope.currentTab = "inbox";

			$(".clickhereInbox").click(function () {
				$(".msg-tabs-wrapper .thisTab").hide();
				$(".msg-tabs-wrapper .clickhereInboxBox").show();
				$('.msg-tabs-wrapper .current').removeClass('current');
				$(this).addClass('current');
				$scope._showDetailFlag = false;
				$scope._msgDetail = {};
				$scope._replyMsg = {};
                $scope.pagination['PageNumber'] = $scope._inboxCurrentPage;
				getInboxMsg();
				$scope.tempMsgState = '';
                $scope.tab = 'inbox';
                $scope.currentTab = "inbox";
				resetCheckAllBoxes();
				//console.log(location.pathname.split('#').pop());
			});

			$(".clickhereSentMail").click(function () {
				$(".msg-tabs-wrapper .thisTab").hide();
				$(".msg-tabs-wrapper .clickhereSentMailBox").show();
				$('.msg-tabs-wrapper .current').removeClass('current');
				$(this).addClass('current');
				$scope._showDetailFlag = false;
				$scope._msgDetail = {};
				$scope._replyMsg = {};
                $scope.pagination['PageNumber'] = $scope._sentmailCurrentPage;;
				getSentMsg();
				$scope.tempMsgState = '';
                $scope.tab = 'sent';
                $scope.currentTab = "sent";
				resetCheckAllBoxes();
			});

			$(".clickhereAllMail").click(function () {
				$(".msg-tabs-wrapper .thisTab").hide();
				$(".msg-tabs-wrapper .clickhereAllMailBox").show();
				$('.msg-tabs-wrapper .current').removeClass('current');
				$(this).addClass('current');
				$scope._showDetailFlag = false;
				$scope._msgDetail = {};
				$scope._replyMsg = {};
				$scope.pagination['PageNumber'] = 1;
				getDraftMsg();
				$scope.tempMsgState = '';
				$scope.tab = 'draft';
				resetCheckAllBoxes();
			});

			$scope.$watch(
				function ($scope) {
					return $scope.deleteSentIds.length;
				},
				function (newValue) {
					if (newValue !== $scope._sentMsg.length) {
						$('#chkSentAll').prop('checked', false);
					}
					else if ($scope._sentMsg.length !== 0) {
						$('#chkSentAll').prop('checked', true);
					}
				}
			);

			$scope.$watch(
				function ($scope) {
					return $scope.deleteDraftIds.length;
				},
				function (newValue) {
					if (newValue !== $scope._draftMsg.length) {
						$('#chkDraftAll').prop('checked', false);
					}
					else if ($scope._draftMsg.length !== 0) {
						$('#chkDraftAll').prop('checked', true);
					}
				}
			);

			$scope.$watch(
				function ($scope) {
					return $scope.deleteInboxIds.length;
				},
				function (newValue) {
					if (newValue !== $scope._inboxMsg.length) {
						$('#chkInboxAll').prop('checked', false);
					}
					else if ($scope._inboxMsg.length !== 0) {
						$('#chkInboxAll').prop('checked', true);
					}
				}
			);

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

			$scope.closeReplyDialog = function () {

				$scope.tempMsgState = '';
				$scope.tempMsgState = '';

			};

			$scope.deleteMessageFromOpenState = function (guidForDelete) {
				if ($scope.tab === 'inbox') {
					$scope.deleteInboxIds = [];
					$scope.deleteInboxIds.push(guidForDelete);
					$scope._deleteInboxMsg();
					$('.clickhereInbox').trigger('click');
				}
				else if ($scope.tab === 'sent') {
					$scope.deleteSentIds = [];
					$scope.deleteSentIds.push(guidForDelete);
					$scope._deletePrivateMsg('sent');
					$('.clickhereSentMail').trigger('click');
				}
			};

			$scope.recipientInMessageCompExp = function () {
				global.slideModalMinMax('#recipientInMessage', '.page-header', 'M');
			};

			$("#signatureSliderCloseBtn").click(function (e) {
				global.slideModalShow('#signatureSlider', '.page-header', 'M');
			});

			$('#signatureSliderCompExp').click(function () {
				global.slideModalMinMax('#signatureSlider', '.page-header', 'M');
			});

			setTimeout(function () {
				divExpand('#firstpopup');
			}, 1000);

			//Msg snippet
			$scope.msgSnippet = {};
			$scope._msgSnippetList = [];
			var initMsgSnippet = function (snippet) {
				if (snippet) {
					$scope.msgSnippet = {
						SnippetId: snippet.SnippetId,
						Title: snippet.Title,
						Subject: snippet.Subject,
						Body: snippet.Body,
						OrganizationId: snippet.OrganizationId
					};
				}
				else {
					$scope.msgSnippet = {
						SnippetId: "",
						Title: "",
						Subject: "",
						Body: "",
						OrganizationId: _orgId
					};
				}
			}

			var getMsgSnippetList = function () {
				API.get("/Organization/GetMessageSnippetList/" + _orgId, { ShowLoader: true }).then(function (data) {
					if (data.Data) {
						$scope._msgSnippetList = data.Data;
					} else {
						$scope._msgSnippetList = [];
					}
				});
			}

			$scope.openMsgSnippetListSlider = function () {
				getMsgSnippetList();
				global.slideModalShow("#msgSnippetListSlider", ".page-header", "M");
			}

			$scope.openAddMsgSnippetSlider = function (snippet) {
				initMsgSnippet(snippet);
				global.slideModalShow("#addMsgSnippetSlider", ".page-header", "M");
			}

			$scope._saveMsgSnippet = function () {
				var model = {
					SnippetId: $scope.msgSnippet.SnippetId || 0,
					Title: $scope.msgSnippet.Title,
					Subject: $scope.msgSnippet.Subject,
					Body: $scope.msgSnippet.Body,
					OrganizationId: $scope.msgSnippet.OrganizationId
				};
				API.post("/Organization/SaveMessageSnippet", JSON.stringify(model)).then(function (data) {
					//refresh snippet list
					getMsgSnippetList();
                   
                    global.slideModalShow("#addMsgSnippetSlider", ".page-header", "S");
				});
			}

			$scope.useThisSnippet = function (snippet) {
				$scope._newMsg.Subject = snippet.Subject ? snippet.Subject : "";
				$scope._newMsg.Text = snippet.Body ? snippet.Body : "";

				$rootScope.sliderClose('#msgSnippetListSlider', 'M');
			}

			$scope._deleteMsgSnippet = function (snippetId) {
				dialogService.showDialog("Delete Confirmation", "Do you want to delete this template?").then(function (res) {
					API.delete("/Organization/DeleteMessageSnippet/" + snippetId + "/" + _orgId).then(function (data) {
						getMsgSnippetList();
						//$rootScope.sliderClose('#msgSnippetListSlider', 'M');
					});
				});
			}

			$(document).on('click', '#recipientInMessageCloseBtn , #recipientInMessage .save-edit', function () {
				$('#secondpopup .added-invities-section-toggle').unbind('click');
			});

			$(document).on('click', 'body', function () {
				if ($('#secondpopup').find('.added-invities-section').height() > 170) {
					$('#secondpopup').find('.added-invities-section-toggle').css({ 'display': 'block' });
					$('#secondpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
				}
				else {
					$('#secondpopup').find('.added-invities-section-toggle').css({ 'display': 'none' });
					$('#secondpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
				}

				if ($('#firstpopup').find('.added-invities-section').height() > 170) {
					$('#firstpopup').find('.added-invities-section-toggle').css({ 'display': 'block' });
					$('#firstpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
				}
				else {
					$('#firstpopup').find('.added-invities-section-toggle').css({ 'display': 'none' });
					$('#firstpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
				}

				if ($('#thirdpopup').find('.added-invities-section').height() > 170) {
					$('#thirdpopup').find('.added-invities-section-toggle').css({ 'display': 'block' });
					$('#thirdpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
				}
				else {
					$('#thirdpopup').find('.added-invities-section-toggle').css({ 'display': 'none' });
					$('#thirdpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
				}

				if ($('#fourthpopup').find('.added-invities-section').height() > 170) {
					$('#fourthpopup').find('.added-invities-section-toggle').css({ 'display': 'block' });
					$('#fourthpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
				}
				else {
					$('#fourthpopup').find('.added-invities-section-toggle').css({ 'display': 'none' });
					$('#fourthpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
				}


			});

			global.sliderResize();


			// attach file in msg compose
			var initMsgFile = function () {
				$scope.msgFileUpload = [];
				$scope.msgFiles = [];
			}
			initMsgFile();


			$scope.onMsgFileSelect = function ($files) {
				if ($files) {
					for (var i = 0; i < $files.length; i++) {
						$scope.msgFiles.push($files[i]);
					}

				}
			}
			$scope.abortMsgFileUpload = function (index) {
				$scope.msgFileUpload[index].abort();
			}
			$scope.removeMsgFile = function (idx) {
				$scope.msgFiles.splice(idx, 1);
			}

		}]);

})(angular.module('AdminCoachModuleSPA'));