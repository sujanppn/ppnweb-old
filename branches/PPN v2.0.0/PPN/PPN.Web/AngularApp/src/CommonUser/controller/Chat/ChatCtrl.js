
(function (module) {

	module.controller('ChatCtrl', ['$scope', 'API', '$timeout', 'localStorageService', 'alertService', '$rootScope', 'dialogService',
		function ($scope, API, $timeout, localStorageService, alertService, $rootScope, dialogService) {

			window.document.title = "Chat";

			var _orgId = localStorageService.getOrgId();
			var _seasonId = localStorageService.getSeasonId();
			$scope._userType = localStorageService.getUserType();
			var userFullName = localStorageService.myFullName();
			$scope.userObj = {
				UserId: parseInt(localStorageService.userId)
			};
			$scope.isMobile = ($(window).width() < 768);
			$scope.orgPlayerList = [];
			$scope._activeChat = {};
			$scope._activeChatHistory = [];
			$scope._activeChat.IsAdmin = [];
			$scope.dummyUserImg = baseURL + "/Content/assets/images/avatar_small.png";

			function clearContents(element) {
				element.value = '';
			}
			//clear active chat & selected chat history
			var clearActiveChat = function () {
				$scope._activeChat = {};
				$scope._activeChatHistory = [];
			}

			var hub;
			var chatHubStart = function () {
				try {
					hub = $.connection.chatHub;
					$.connection.hub.url = apiBaseURL + "/signalr";
					// if(localStorage._Token)
					$.connection.hub.qs = { 'access_token': localStorage._Token };
					$.connection.hub.start().done(function () {
						//hub.server.subscribe(userFullName);
					}, function (res) {
						//console.log(res);
					});
					$.connection.hub.reconnecting(function () {
						// To-do reconnecting message 
					});
					$.connection.hub.disconnected(function () {
						/* setTimeout(function () {
							 $.get(apiURL + '/Values/GetCurrentDate').success(function (res) {
								 if (moment(res) > moment(localStorage._TokenExpires)) {
									 if (global.requestRefreshToken) {
										 global.requestRefreshToken = false;
										 global.renewToken();
									 }
								 }
								 else {
									 //Redirect to Unauthorized page OR post unauthorized message
									 inform.add('Your session has expired. Please log in again.', { "type": "danger", "ttl": 3000 });
									 //logout
								 }
							 });
							 
						 }, 5000); // Restart connection after 5 seconds.you can set the time based your requirement
						 */
					});
				}
				catch (e) {
					console.log(e);
				}
			};
			chatHubStart();

			var scrollDown = function () {
				$timeout(function () {
					var div = document.getElementById('divChatBoxId');
					div.scrollTop = div.scrollHeight - div.clientHeight;
				}, 200)
			};

			var handleUnReadCount = function (chatId) {

				for (var i = 0; i < $scope._recentChats.length; i++) {
					if ($scope._recentChats[i].ChatId == chatId) {
						$scope._recentChats[i].UnReadCount += 1;
						break;
					}
				}
			};
			$scope.newMsg = {
				Message: ""
			};

			var idxRecentChat = null;
			try {
				hub.client.ReceiveMessage = function (msg) {
					//console.log(msg);
					//handleUnReadCount(msg.ChatId);

					idxRecentChat = global.getMatchedIndexByObject($scope._recentChats, "ChatId", msg.ChatId);
					if (idxRecentChat > -1) {
						if ($scope._activeChat.ChatId == msg.ChatId) {
							$scope._activeChatHistory.push(msg);
						}
						else {
							$scope._recentChats[idxRecentChat].UnReadCount = $scope._recentChats[idxRecentChat].UnReadCount || 0;
							$scope._recentChats[idxRecentChat].UnReadCount += 1;
							$scope._recentChats[idxRecentChat].Message = global.isNull(msg.Message, "").substring(0, 85); // ref from sp
						}
					}
					else {
						$scope.getRecentChat();
					}

					//scroller down....here
					scrollDown();
					$scope.$apply();
				}
			}
			catch (e) {
				console.log(e);
			}

			//set active chat
			var setActiveChat = function (chat, from) {

				if (from === "RecentChat") {
					$scope._activeChat = {
						ChatId: chat.ChatId,
						ChatWithUserFullName: chat.ChatWithUserFullName,
						ReplyDate: chat.LastReplyDate,
						GroupName: chat.GroupName,
						ChatWithUserImage: chat.ChatWithUserImage || "",
						IsAdmin: chat.AdminUserIds.indexOf($scope.userObj.UserId) > -1 ? true : false
					};
				}
				else if (from === "Contacts") {
					$scope._activeChat = {
						ChatId: 0,
						ChatWithUserFullName: chat.FullName,
						UserId: chat.Id.split(":")[0],
						GroupName: "",
						ReplyDate: "",
						ChatWithUserImage: chat.ProfileImage || ""

					};
				}
			}

			$scope._recentChats = [];
			$scope.getRecentChat = function () {
				API.get("/Chat/RecentChatGet").then(function (data) {
					$scope._recentChats = data.Data;
				});
			}
			$scope.getRecentChat();

			var msg = {};
			$scope.sendMsg = function () {

				// check connection
				if ($.connection.hub && $.connection.hub.state === $.signalR.connectionState.disconnected) {
					try {
						$.connection.hub.start();
					} catch (ex) {
						console.log(ex);
					}
				}

				msg = {
					ChatId: $scope._activeChat.ChatId,
					ChatMemberUserId: $scope._activeChat.UserId,
					Message: $scope.newMsg.Message,
					MessageType: $scope._activeChat.GroupName ? "G" : "I"
				};
				var config = { ShowSuccessMessage: false, LoaderText: "Sending.." };
				API.post("/Chat/ChatUpdate", msg, config).then(function (data) {
					// update view
					//  $scope._activeChatHistory.push(data.Data);
					$scope.newMsg.Message = "";
					scrollDown();

					if (msg.ChatId <= 0 || msg.ChatId == null) {
						var chat = global.getMatchedPropertyByProperty($scope._recentChats, 'LastReplyUser', $scope._activeChat.UserId, null);
						if (!chat) {
							$scope._activeChat.ChatId = data.Data.ChatId;
						}
					}

					// do not call this - only temporary
					$scope.getRecentChat();
				});
			};

			$scope.viewChat = function (chat) {
				$scope.newMsg.Message = "";
				setActiveChat(chat, "RecentChat");
				$scope._activeChatHistory = [];
				getChatHistory(chat.ChatId);
				$scope.getRecentChat();

				if ($scope.isMobile) {
					global.slideModalShow('#chatMobileSlider', '.page-header', 'F');
				}
				scrollDown();
			}

			$scope.startChat = function (u) {

				if (u.Id.split(":")[1] === 'G' || u.Id.split(":")[1] === 'T') {
					//Team and Group is filtered out already in contact list
					return;
				}

				setActiveChat(u, "Contacts");

				for (var i = 0; i < $scope._recentChats.length; i++) {
					if ($scope._recentChats[i].ChatWithUserId == u.Id.split(":")[0]) {
						$scope._activeChat.ChatId = $scope._recentChats[i].ChatId;
						$scope._activeChat.ReplyDate = $scope._recentChats[i].LastReplyDate;

						//get ChatHistory
						//switch to recent chat tab

						break;
					}
				}
				$scope._activeChatHistory = [];
				getChatHistory($scope._activeChat.ChatId, u.Id.split(":")[0]);

				if ($scope.isMobile) {
					global.slideModalShow('#chatMobileSlider', '.page-header', 'F');
				}
			};

			var chatHistoryParams;
			var getChatHistory = function (chatId, chatWithUserId) {
				if (!chatId) {
					return;
				}
				chatHistoryParams = {
					ChatId: chatId,
					ChatWithUserId: chatWithUserId,
					PageNumber: 1,
					PageSize: 10,
					IsShowAll: false
				};
				API.getWithParams("/Chat/ChatHistroyGet", chatHistoryParams).then(function (data) {
					$scope._activeChatHistory = data.Data;
				});
			};

			$scope.orgPlayerList = [];
			$scope.contactList = [];
			$scope.getOrgPlayers = function () {
				var filterOptions = {
					OrgId: _orgId,
					Page: 1,
					PageSize: 200,
					Dir: "",
					Field: "",
					SeasonId: _seasonId,
					SearchText: '',
					AgeGroupIdArray: '',
					GraduationYearArray: '',
					Type: '', //'P,C,I,T,G'
					FromCurrentSeasonOnly: false,
					ShowAll: true
				};

				API.getWithParams('/Message/GetTeamAndIndividualWithFilter', filterOptions).then(function (data) {
					if (data.Data && data.Data.TeamAndIndividuals) {
						$scope.contactList = angular.copy(data.Data.TeamAndIndividuals, $scope.contactList);
						//Filter out team & groups for instant chat contacts
						$scope.orgPlayerList = data.Data.TeamAndIndividuals.filter(function (p) {
							return (p.UserType === "C") || (p.UserType === "P") || (p.UserType === "I");
						});
					}
					else {
						$scope.contactList = [];
						$scope.orgPlayerList = [];
					}
				});
			};

			$scope.getOrgPlayers();

			//Chat Group
			$scope.filterGroup = {
				Name: "",
				Type: "",
				MemberName: ""
			};
			var initGroupChat = function () {
				$scope._newGroup = {
					ChatId: 0,
					Name: "",
					Members: []
				};
				$scope.filterGroup.Name = "";
				$scope.filterGroup.Type = "";
				$scope.filterGroup.MemberName = "";
			}
			initGroupChat();

			$scope.openChatGroupSlider = function (chatId) {
				initGroupChat();
				if (chatId) {
					$scope._newGroup.Name = $scope._activeChat.GroupName;
					$scope._newGroup.ChatId = $scope._activeChat.ChatId;
					getChatMembers(chatId).then(function (data) {
						if (data.Data) {
							// select chat members
							var members = data.Data;
							var matchedMember = null;
							if (members !== 0) {
								for (var i = 0; i < $scope.orgPlayerList.length; i++) {
									if ($scope.orgPlayerList[i].UserType === "P" || $scope.orgPlayerList[i].UserType === "C") {
										matchedMember = global.getMatchedPropertyByProperty(members, "UserId", parseInt($scope.orgPlayerList[i].Id.split(":")[0]));
										if (matchedMember !== null) {
											$scope.orgPlayerList[i].IsChecked = true;
											$scope._newGroup.Members.push($scope.orgPlayerList[i]);
										}
										else {
											$scope.orgPlayerList[i].IsChecked = false;
										}
									}
									else {
										$scope.orgPlayerList[i].IsChecked = false;
									}
								}
							}

						}
					});
				}

				//$scope.getOrgPlayers();
				global.slideModalShow('#chatGroupSlider', '.page-header', 'S');
			}

			$scope.saveChatGroup = function () {

				if (!$scope._newGroup.Name) {
					alertService.showDialog("Data Invalid", "Group name is required.");
					return;
				}
				// handle team & group ids WIP
				var userIds = [], seasonTeamIds = [], orgGroupIds = [];
				angular.forEach($scope._newGroup.Members, function (member) {
					if (member.UserType === 'I' || member.UserType === 'P' || member.UserType === 'C') {
						userIds.push(member.Id.split(":")[0]);
					}
					else if (member.UserType === 'G') {
						orgGroupIds.push(member.Id.split(":")[0]);
					}
					else if (member.UserType === 'T') {
						seasonTeamIds.push(member.Id.split(":")[0]);
					}
				});

				if (!userIds.length && !seasonTeamIds && !orgGroupIds) {
					return;
				}

				var model = {
					ChatId: $scope._newGroup.ChatId || 0,
					InvitiesUserIds: userIds.toString(),
					GroupName: $scope._newGroup.Name,
					SeasonTeamIds: seasonTeamIds.toString(),
					OrgGroupIds: orgGroupIds.toString()
				};

				var config = {
					DefaultSuccessMessage: "New group \"" + model.GroupName + "\" has been created."
				};
				API.post("/Chat/ChatGroupCreate", model).then(function (data) {
					if (data.Data) {
						//set active chat => chatId
						var chat = data.Data;
						$scope._activeChat = {
							ChatId: chat.ChatId,
							ChatWithUserFullName: "", //chat.ChatWithUserFullName,
							ReplyDate: "", //chat.LastReplyDate,
							GroupName: chat.GroupName,
							IsAdmin: $scope.userObj.UserId
						};
						$rootScope.sliderClose('#chatGroupSlider', 'S');
					}
				});
			}

			$scope.setChatAdmin = function (chatId, userId) {
				var model = {
					ChatId: chatId,
					AdminUserId: userId
				};
				API.post("/Chat/GroupChatAdminAdd", model).then(function (data) {
					//update UI
				});
			}

			var chatMemberList = [];
			var getChatMembers = function (chatId) {
				return API.get("/Chat/GroupChatMemberGet/" + chatId, { ShowLoader: true });
			}

			$scope._groupMembers = [];
			$scope.viewGroupMembers = function (chatId, userId) {
				if (!chatId) return;
				$scope._newGroup.Name = $scope._activeChat.GroupName;
				$scope._newGroup.ChatId = $scope._activeChat.ChatId;

				getChatMembers(chatId).then(function (data) {
					if (data.Data) {
						$scope._groupMembers = data.Data;
					}
				});

				global.sliderClose("#chatGroupMemberSlider", "S");
			}

			$scope.onSelectChatGroupMember = function (member) {
				if (member.IsChecked) {
					//if (member.UserType === 'I' || member.UserType === 'P' || member.UserType === 'C') {
					//    member.UserId = member.Id.split(":")[0];
					//}
					//else if (member.UserType === 'G') {
					//    member.OrgGroupId = member.Id.split(":")[0];
					//}
					//else if (member.UserType === 'T') {
					//    member.SeasonTeamId = member.Id.split(":")[0];
					//}
					$scope._newGroup.Members.push(member);
				}
				else {
					var idx = global.getMatchedIndexByObject($scope._newGroup.Members, "Id", member.Id);
					$scope._newGroup.Members.splice(idx, 1);
				}
			}

			$scope.removeChatGroupMember = function (chatId, userId) {

				dialogService.showDialog("Delete Confirmation", "Do you want to remove this member?").then(function () {
					// call delete API
					API.post("/Chat/ChatGroupMemberDelete", { ChatId: chatId, UserIds: userId.toString() }, { DefaultSuccessMessage: "Member removed." }).then(function (res) {
						// refresh member list

						if (userId !== $scope.userObj.UserId) {
							console.log($scope.userObj.UserId);
							getChatMembers(chatId).then(function (data) {
								if (data.Data) {
									$scope._groupMembers = data.Data;
								}
							});
						} else {
							getChatMembers(chatId).then(function (data) {
								if (data.Data) {
									$scope._groupMembers = data.Data;
								}
							});
							$scope._activeChat.IsAdmin = false;
						}
					});


				});

			}

			var deleteChatMessage = function (chatReplyId, deleteForAll) {
				var model = {
					ChatReplyId: chatReplyId,
					DeleteForAll: deleteForAll
				}
				API.post("/Chat/DeleteChatMessage", model).then(function (data) {
					//refresh chat history
					getChatHistory($scope._activeChat.ChatId);
				});
			}

			var deleteRecentChat = function (chatId, msgType) {
				//cases - I,G
				var config = { DefaultSuccessMessage: "Deleted successfully." };
				if (msgType === "G") {
					var model = {
						ChatId: chatId,
						UserIds: $scope.userObj.UserId.toString()
					};
					API.post("/Chat/ChatGroupMemberDelete", model, config).then(function (res) {
						if ($scope._activeChat.ChatId === chatId) {
							clearActiveChat();
						}
						// get recent chat list
						$scope.getRecentChat();
					});
				}
				else if (msgType === "I") {
					API.post("/Chat/DeleteChat/" + chatId, null, config).then(function (res) {
						if ($scope._activeChat.ChatId === chatId) {
							clearActiveChat();
						}
						// get recent chat list
						$scope.getRecentChat();
					});
				}
			}

			//Context Menu - Right click options

			//Delete chat
			$scope.menuOptionsRecentChat = function (groupName) {
				if (groupName) {
					return [
						['Leave and delete', function ($itemScope, $event, model) {
							dialogService.showDialog("Delete Confirmation", "Do you want to leave and delete this chat?").then(function (res) {
								deleteRecentChat(model, "G");
							});
						}]
					];
				}
				else {
					return [
						['Delete this chat', function ($itemScope, $event, model) {
							//alert($itemScope.c.ChatId);
							dialogService.showDialog("Delete Confirmation", "Do you want to delete this chat?").then(function (res) {
								deleteRecentChat(model, "I");
							});
						}]
					];
				}
			}

			//Delete chat msg
			$scope.menuOptionsChatMsg = function (repliedBy) {
				if (repliedBy === $scope.userObj.UserId) {
					return [
						['Delete for myself', function ($itemScope, $event, model) {
							dialogService.showDialog("Delete Confirmation", "Do you want to delete this message?").then(function (res) {
								deleteChatMessage(model, false);
							});
						}],
						['Delete for everyone', function ($itemScope, $event, model) {
							dialogService.showDialog("Delete Confirmation", "Do you want to delete this message from everyone?").then(function (res) {
								deleteChatMessage(model, true);
							});
						}]
					];
				}
				else {
					return [
						['Delete for myself', function ($itemScope, $event, model) {
							dialogService.showDialog("Delete Confirmation", "Do you want to delete this message?").then(function (res) {
								deleteChatMessage(model, false);
							});
						}]
					];
				}
			}

		}]);

})(angular.module('ChatAppModule', []));