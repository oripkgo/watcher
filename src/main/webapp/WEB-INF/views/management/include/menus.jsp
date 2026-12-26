<%--
  Created by IntelliJ IDEA.
  User: oripk
  Date: 2024-02-11
  Time: 오후 1:57
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>


<aside class="sidebar">
    <div class="profile" onclick="location.href='${globalVar.managementMain}'">
        <img src="https://i.pravatar.cc/100" alt="프로필">
        <div class="profile-title-wrap">
            <h2 class="mystory_title"></h2>
            <button type="button" class="blog-title-edit-btn" onclick="openBlogTitleModal(event)" title="블로그명 변경">
                수정
            </button>
        </div>
    </div>
    <button class="menu-toggle" onclick="toggleMenu()">☰ 메뉴</button>
    <ul class="menu-area" id="menu">
        <li><a href="${globalVar.managementBoard}">게시글 관리</a></li>
        <li><a href="${globalVar.managementCategory}">카테고리 관리</a></li>
        <li><a href="${globalVar.managementNotice}">공지관리</a></li>
        <li><a href="${globalVar.managementBoardExternal}">내 활동 내역</a></li>
        <li><a href="${globalVar.managementSetting}">설정</a></li>
        <li><a href="${globalVar.managementStatistics}">방문 통계</a></li>
    </ul>
</aside>

<!-- 블로그명 변경 모달 -->
<div id="blogTitleModal" class="modal-backdrop" aria-hidden="true" onclick="closeBlogTitleModal()">
    <div class="modal-card" onclick="event.stopPropagation()">
        <h3 class="section-title">블로그명 변경</h3>
        <div class="modal-body">
            <label for="blogTitleInput">블로그 이름</label>
            <input type="text" id="blogTitleInput" maxlength="15" placeholder="새 블로그명을 입력하세요"/>
            <small class="help-text">최대 15자까지 입력할 수 있습니다.</small>
        </div>
        <div class="modal-actions">
            <button type="button" class="btn-secondary" onclick="closeBlogTitleModal()">취소</button>
            <button type="button" class="btn-primary" id="saveBlogTitleBtn" onclick="saveBlogTitle()">저장</button>
        </div>
    </div>
</div>

<script>
    if (window.loginYn) {
        $("img", ".profile").attr("src", window.memProfileImg);
    }

    $(".mystory_title").text(window.storyTitle || "");

    function toggleMenu() {
        document.getElementById('menu').classList.toggle('active');
    }

    function openBlogTitleModal(event) {
        if (event) {
            event.stopPropagation();
        }
        const currentTitle = window.storyTitle || $(".mystory_title").first().text().trim();
        $("#blogTitleInput").val(currentTitle);
        $("#blogTitleModal").addClass("is-open").attr("aria-hidden", "false");
        setTimeout(function () {
            $("#blogTitleInput").focus();
        }, 0);
    }

    function closeBlogTitleModal() {
        $("#blogTitleModal").removeClass("is-open").attr("aria-hidden", "true");
    }

    function saveBlogTitle() {
        const newTitle = $("#blogTitleInput").val().trim();
        if (!newTitle) {
            alert("블로그명을 입력해 주세요.");
            $("#blogTitleInput").focus();
            return;
        }

        if (newTitle.length > 15) {
            alert("블로그명은 15자 이하로 입력해 주세요.");
            $("#blogTitleInput").focus();
            return;
        }

        const $btn = $("#saveBlogTitleBtn");
        $btn.prop("disabled", true);

        comm.request({
            url: "/management/setting/story/title",
            method: "PUT",
            data: JSON.stringify({storyTitle: newTitle}),
            contentType: "application/json"
        }, function (resp) {
            $btn.prop("disabled", false);
            if (resp && resp.code === "0000") {
                const appliedTitle = resp.storyTitle || newTitle;

                window.storyTitle = appliedTitle;
                $(".mystory_title").text(appliedTitle);

                try {
                    const rawSession = localStorage.getItem("sessionData");
                    const sessionData = rawSession ? JSON.parse(rawSession) : {};

                    if (sessionData && typeof sessionData === "object") {
                        sessionData.storyTitle = appliedTitle;
                        localStorage.setItem("sessionData", JSON.stringify(sessionData));
                    }
                } catch (error) {
                    console.warn("sessionData 동기화 실패:", error);
                }

                closeBlogTitleModal();
            } else {
                alert((resp && resp.message) || "블로그명 변경에 실패했습니다.");
            }
        });
    }

    $(document).on("keydown", "#blogTitleInput", function (e) {
        if (e.key === "Enter") {
            e.preventDefault();
            saveBlogTitle();
        } else if (e.key === "Escape") {
            closeBlogTitleModal();
        }
    });
</script>
